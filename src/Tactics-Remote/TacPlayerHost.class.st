"
I run the code of one player, in the player's VM, for an arena in another. The VM starts me with connectTo:token:, and I serve the arena until it closes the connection.

The arena sends me messages (see TacPlayerMachine): play: a TacRemoteTurn, reply: a copy of the battle to the AI that waits for it, ask:battle:number: a question, and endTurn:, after which I stop the player's code and say 'ready'. I trust them: they come whole, through Fuel.

A question is an object of the game. It answers answerKeeping: aDictionary with fields (see TacFields), in the process of the player's code.

I run each turn and each question in a TacPlayerProcess, so that I can stop it. I keep the AIs of a battle, one for each unit, and what the questions keep, until the next battle. A process of my own sends what is in my outbox, so that a slow connection holds nothing else.
"
Class {
	#name : 'TacPlayerHost',
	#superclass : 'Object',
	#instVars : [
		'channel',
		'outbox',
		'battleNumber',
		'link',
		'process',
		'kept'
	],
	#category : 'Tactics-Remote',
	#package : 'Tactics-Remote'
}

{ #category : 'running' }
TacPlayerHost class >> connectTo: aPort token: aString [
	"Serve the arena that listens to aPort of this computer, until it closes the connection. aString is the token it gave the VM."

	| socket |
	socket := Socket newTCP.
	socket connectTo: NetNameResolver loopBackAddress port: aPort waitForConnectionFor: 10.
	(self on: (TacChannel on: socket maxFrameSize: self maxFrameSize)) serveWithToken: aString
]

{ #category : 'rules' }
TacPlayerHost class >> maxFrameSize [
	"In bytes. A battle takes a few thousand."

	^ 64 * 1024 * 1024
]

{ #category : 'instance creation' }
TacPlayerHost class >> on: aChannel [

	^ self new setChannel: aChannel
]

{ #category : 'arena messages' }
TacPlayerHost >> ask: aQuestion battle: anInteger number: anotherInteger [
	"Have the player's code answer aQuestion."

	self startBattle: anInteger.
	link := TacPlayerLink number: anotherInteger outbox: outbox.
	self run: [ link answer: aQuestion keeping: kept ] named: 'A player''s answer'
]

{ #category : 'private' }
TacPlayerHost >> checkMemory [
	"Stop an AI that takes too much memory, before the VM runs out of it, and tell the arena."

	(process isNotNil and: [ process usesTooMuchMemory ]) ifFalse: [ ^ self ].
	self stopAI.
	link send: #( 'problem' 'used too much memory' )
]

{ #category : 'private' }
TacPlayerHost >> classNamed: aString [

	^ Smalltalk globals at: aString asSymbol ifAbsent: [ self error: 'there is no class ' , aString ]
]

{ #category : 'arena messages' }
TacPlayerHost >> endTurn: aNumber [
	"Stop the AI, whatever it does, and say that I am ready for the next turn."

	self stopAI.
	outbox nextPut: (TacFields bytesOf: {
				 aNumber.
				 'ready' })
]

{ #category : 'arena messages' }
TacPlayerHost >> play: aRemoteTurn [
	"Have the AI of a unit play a turn. It is made at its first turn in the battle, in its own process like the rest of its code."

	self startBattle: aRemoteTurn battleNumber.
	link := TacPlayerLink number: aRemoteTurn number outbox: outbox.
	link
		aiBlock: [ kept at: aRemoteTurn unitName ifAbsentPut: [ (self classNamed: aRemoteTurn aiName) new ] ]
		thinkingTime: aRemoteTurn thinkingTime.
	self run: [ link play: (aRemoteTurn battle turnFor: aRemoteTurn unitName link: link) ] named: aRemoteTurn unitName , '''s AI'
]

{ #category : 'arena messages' }
TacPlayerHost >> reply: aBattle [
	"Answer the AI that waits for the battle as it is now."

	link reply: aBattle
]

{ #category : 'private' }
TacPlayerHost >> run: aBlock named: aString [

	process := TacPlayerProcess running: aBlock named: aString.
	process start
]

{ #category : 'private' }
TacPlayerHost >> sendOutbox [
	"Send what comes in my outbox, until the connection breaks."

	[ [ channel send: outbox next ] repeat ]
		on: Error
		do: [ :error | error return ]
]

{ #category : 'running' }
TacPlayerHost >> serveNext [
	"Do what the arena sends next. When nothing comes for a while, look at the memory the AI takes."

	| frame |
	frame := channel nextFrameWithin: TacPlayerProcess watchInterval ifNone: [ ^ self checkMemory ].
	(FLMaterializer materializeFromByteArray: frame) sendTo: self
]

{ #category : 'running' }
TacPlayerHost >> serveWithToken: aString [
	"Show aString, then do what the arena says until it closes the connection."

	| sender |
	outbox nextPut: (TacFields bytesOf: { aString }).
	sender := [ self sendOutbox ] forkAt: Processor activePriority named: 'Player''s host, sending'.
	[ [ self serveNext ] repeat ]
		on: NetworkError
		do: [ :closed | closed return ].
	self stopAI.
	sender terminate.
	channel close
]

{ #category : 'initialization' }
TacPlayerHost >> setChannel: aChannel [

	channel := aChannel.
	outbox := SharedQueue new.
	kept := Dictionary new
]

{ #category : 'private' }
TacPlayerHost >> startBattle: anInteger [
	"Forget what the player's code kept, unless it is for the battle numbered anInteger. Stop what still runs."

	self stopAI.
	anInteger = battleNumber ifTrue: [ ^ self ].
	battleNumber := anInteger.
	kept := Dictionary new
]

{ #category : 'private' }
TacPlayerHost >> stopAI [

	process ifNil: [ ^ self ].
	link endTurn.
	process end.
	process := nil
]
