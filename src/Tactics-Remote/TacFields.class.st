"
I write a list of texts, small integers and cells as bytes, and read it back. It is all a player's VM may send to the arena: reading it makes objects of the system's own classes, and runs no code of the player.

Each field is a byte that says what it is, then its bytes: 8 for an integer, twice 8 for a cell, and for a text its size in bytes, then its characters in UTF-8. What is none of these is sent as nil: the arena's checks refuse it, as they refuse the object it stands for.

	TacFields fieldsIn: (TacFields bytesOf: { 'Ann'. 3. 2@1 }) ifBroken: [ #() ]
"
Class {
	#name : 'TacFields',
	#superclass : 'Object',
	#category : 'Tactics-Remote',
	#package : 'Tactics-Remote'
}

{ #category : 'writing' }
TacFields class >> bytesOf: someObjects [

	^ ByteArray streamContents: [ :stream | someObjects do: [ :each | self write: each on: stream ] ]
]

{ #category : 'private' }
TacFields class >> cellMark [

	^ 3
]

{ #category : 'reading' }
TacFields class >> fieldsIn: aByteArray ifBroken: aBlock [
	"The objects aByteArray was written from, or the value of aBlock when it was not written by bytesOf:."

	| stream |
	stream := aByteArray readStream.
	^ [ Array streamContents: [ :fields | [ stream atEnd ] whileFalse: [ fields nextPut: (self nextFieldOf: stream) ] ] ]
		  on: Error
		  do: [ :error | error return: aBlock value ]
]

{ #category : 'private' }
TacFields class >> integerMark [

	^ 2
]

{ #category : 'accessing' }
TacFields class >> maxTextSize [
	"The characters past this many of a text are not sent. No text a battle takes is that long."

	^ 1000
]

{ #category : 'reading' }
TacFields class >> next: aNumber of: aStream [
	"The next aNumber bytes of aStream, which must hold them."

	(aNumber between: 0 and: aStream size - aStream position) ifFalse: [ ^ self error: 'The bytes end too soon' ].
	^ aStream next: aNumber
]

{ #category : 'reading' }
TacFields class >> nextFieldOf: aStream [

	| mark |
	mark := aStream next.
	mark = self textMark ifTrue: [ ^ (self next: (self nextIntegerOf: aStream) of: aStream) utf8Decoded ].
	mark = self integerMark ifTrue: [ ^ self nextIntegerOf: aStream ].
	mark = self cellMark ifTrue: [ ^ (self nextIntegerOf: aStream) @ (self nextIntegerOf: aStream) ].
	mark = self nilMark ifTrue: [ ^ nil ].
	^ self error: 'No field starts with ' , mark printString
]

{ #category : 'reading' }
TacFields class >> nextIntegerOf: aStream [

	^ (self next: 8 of: aStream) integerAt: 1 size: 8 signed: true
]

{ #category : 'private' }
TacFields class >> nilMark [

	^ 0
]

{ #category : 'private' }
TacFields class >> textMark [

	^ 1
]

{ #category : 'writing' }
TacFields class >> write: anObject on: aStream [

	(TacAIRunner textClasses includes: anObject class) ifTrue: [
			| bytes |
			bytes := (anObject truncateTo: self maxTextSize) utf8Encoded.
			aStream nextPut: self textMark.
			self writeInteger: bytes size on: aStream.
			^ aStream nextPutAll: bytes ].
	anObject class == SmallInteger ifTrue: [
			aStream nextPut: self integerMark.
			^ self writeInteger: anObject on: aStream ].
	(anObject class == Point and: [ anObject x class == SmallInteger and: [ anObject y class == SmallInteger ] ]) ifTrue: [
			aStream nextPut: self cellMark.
			self writeInteger: anObject x on: aStream.
			^ self writeInteger: anObject y on: aStream ].
	aStream nextPut: self nilMark
]

{ #category : 'writing' }
TacFields class >> writeInteger: anInteger on: aStream [

	aStream nextPutAll: ((ByteArray new: 8)
			 integerAt: 1
			 put: anInteger
			 size: 8
			 signed: true;
			 yourself)
]
