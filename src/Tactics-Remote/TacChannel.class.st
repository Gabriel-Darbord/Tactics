"
I send and receive frames over a socket: four bytes of length, then as many bytes.

I read only when asked for a frame (nextFrameWithin:ifNone:), so a program that floods me fills the socket, not my image. A frame that has not arrived whole in time is kept as it is, and goes on arriving at the next call. A frame longer than my limit, and an end of the connection, signal a NetworkError.
"
Class {
	#name : 'TacChannel',
	#superclass : 'Object',
	#instVars : [
		'socket',
		'maxFrameSize',
		'buffer',
		'filled',
		'isInBody'
	],
	#category : 'Tactics-Remote',
	#package : 'Tactics-Remote'
}

{ #category : 'instance creation' }
TacChannel class >> on: aSocket maxFrameSize: aNumber [
	"aSocket is connected. A frame that arrives may hold aNumber bytes."

	^ self new setSocket: aSocket maxFrameSize: aNumber
]

{ #category : 'accessing' }
TacChannel class >> sendingTimeLimit [
	"How long the other side may leave me waiting to send more. It reads at once, unless it hangs."

	^ 5 seconds
]

{ #category : 'closing' }
TacChannel >> close [

	socket destroy
]

{ #category : 'private' }
TacChannel >> isFrameWhole [

	^ isInBody and: [ filled = buffer size ]
]

{ #category : 'receiving' }
TacChannel >> nextFrameWithin: aNumber ifNone: aBlock [
	"The bytes of the next frame, or the value of aBlock when it has not arrived within aNumber milliseconds."

	| start |
	start := Time millisecondClockValue.
	[ self isFrameWhole ] whileFalse: [
			socket
				waitForDataFor: (aNumber - (Time millisecondsSince: start) max: 0) / 1000
				ifClosed: [ ^ ConnectionClosed signal: 'The other side closed the connection' ]
				ifTimedOut: [ ^ aBlock value ].
			self receive ].
	^ [ buffer ] ensure: [ self startHeader ]
]

{ #category : 'private' }
TacChannel >> receive [
	"Take what has arrived. Once the header is whole, make room for the frame it announces."

	filled := filled + (socket receiveAvailableDataInto: buffer startingAt: filled + 1).
	(isInBody or: [ filled < buffer size ]) ifTrue: [ ^ self ].
	self startBodyOf: (buffer unsignedLongAt: 1 bigEndian: true)
]

{ #category : 'sending' }
TacChannel >> send: aByteArray [
	"Send aByteArray as a frame."

	| bytes sent |
	bytes := ((ByteArray new: 4)
		          unsignedLongAt: 1 put: aByteArray size bigEndian: true;
		          yourself) , aByteArray.
	sent := 0.
	[ sent < bytes size ] whileTrue: [
			sent := sent + (socket
				         sendSomeData: bytes
				         startIndex: sent + 1
				         count: (bytes size - sent min: 16384)
				         for: self class sendingTimeLimit asSeconds) ]
]

{ #category : 'initialization' }
TacChannel >> setSocket: aSocket maxFrameSize: aNumber [

	socket := aSocket.
	maxFrameSize := aNumber.
	self startHeader
]

{ #category : 'private' }
TacChannel >> startBodyOf: aNumber [

	aNumber > maxFrameSize ifTrue: [ ^ NetworkError signal: 'A frame of ' , aNumber printString , ' bytes is too long' ].
	isInBody := true.
	filled := 0.
	buffer := ByteArray new: aNumber
]

{ #category : 'private' }
TacChannel >> startHeader [

	isInBody := false.
	filled := 0.
	buffer := ByteArray new: 4
]
