"
I run a host made of a block, to test what a host may do wrong: hosting: gives it the port to connect to and the token to show, talking: a channel on which the token was shown.
"
Class {
	#name : 'TacScriptedMachine',
	#superclass : 'TacLoopbackMachine',
	#instVars : [
		'hostBlock'
	],
	#category : 'Tactics-Tests',
	#package : 'Tactics-Tests'
}

{ #category : 'instance creation' }
TacScriptedMachine class >> channelTo: aPort [

	| socket |
	socket := Socket newTCP.
	socket connectTo: NetNameResolver loopBackAddress port: aPort waitForConnectionFor: 5.
	^ TacChannel on: socket maxFrameSize: 1000000
]

{ #category : 'rules' }
TacScriptedMachine class >> endingTimeLimit [

	^ 300 milliSeconds
]

{ #category : 'instance creation' }
TacScriptedMachine class >> hosting: aBlock [
	"aBlock takes the port to connect to and the token to show."

	^ self new setHostBlock: aBlock
]

{ #category : 'rules' }
TacScriptedMachine class >> startingTimeLimit [

	^ 500 milliSeconds
]

{ #category : 'instance creation' }
TacScriptedMachine class >> talking: aBlock [
	"A machine whose host shows its token, then does what aBlock does with its channel."

	^ self hosting: [ :port :token |
			  | channel |
			  channel := self channelTo: port.
			  channel send: (TacFields bytesOf: { token }).
			  aBlock value: channel ]
]

{ #category : 'host' }
TacScriptedMachine >> hostOn: aPort token: aString [

	hostBlock value: aPort value: aString
]

{ #category : 'initialization' }
TacScriptedMachine >> setHostBlock: aBlock [

	hostBlock := aBlock
]
