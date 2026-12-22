"
I am where the code of one player runs, as the arena sees it: I start a TacPlayerHost somewhere, talk to it, and start another when it is lost. My subclasses say where: TacPlayerVM in a VM of its own.

I trust nothing the host sends. It is lost when it closes the connection, sends what is no list of fields, or does not end an AI in time. Each loss signals a TacPlayerLost, and the AIs of the battle start again without their memory. After maxLosses in a battle, I start no more.

I play one battle at a time: send me startBattle before each. stop ends the host; the next turn starts another.

ask:within:ifFailed: asks the player's code a question instead of a turn, such as what its coach decides.

A TacRemoteController plays units through me:

	| machine |
	machine := TacPlayerVM image: 'players/ann.image' asFileReference.
	machine startBattle.
	battle control: 'Ann' with: (TacRemoteController ai: 'AnnsAI' on: machine)
"
Class {
	#name : 'TacPlayerMachine',
	#superclass : 'Object',
	#instVars : [
		'channel',
		'battleNumber',
		'turnNumber',
		'losses'
	],
	#category : 'Tactics-Remote',
	#package : 'Tactics-Remote'
}

{ #category : 'rules' }
TacPlayerMachine class >> endingTimeLimit [
	"How long a host may take to end an AI. One that took too much memory needs a second (see TacPlayerProcess class>>unwindingTimeLimit)."

	^ 3 seconds
]

{ #category : 'rules' }
TacPlayerMachine class >> maxLosses [
	"How many hosts a player may lose in one battle."

	^ 3
]

{ #category : 'rules' }
TacPlayerMachine class >> maxRequestSize [
	"In bytes. A host that sends a longer request is lost."

	^ 16384
]

{ #category : 'rules' }
TacPlayerMachine class >> startingTimeLimit [
	"How long a host may take to connect."

	^ 20 seconds
]

{ #category : 'playing' }
TacPlayerMachine >> ask: aQuestion within: aDuration ifFailed: aBlock [
	"The fields the player's code answers aQuestion with, or the value of aBlock, given the reason, when it does not answer in time (see TacPlayerProcess class>>ask:within:named:ifFailed:). aQuestion is an object of the game that answers answerKeeping: on the other side (see TacPlayerHost)."

	| fields |
	turnNumber := turnNumber + 1.
	fields := [
		          channel ifNil: [ self connect ].
		          self send: (Message selector: #ask:battle:number: arguments: {
					           aQuestion.
					           battleNumber.
					           turnNumber }).
		          self nextRequestWithin: aDuration asMilliSeconds ifNone: [ #( 'problem' 'ran out of time' ) ] ]
		          on: TacPlayerLost
		          do: [ :lost |
				          lost return: {
						          'problem'.
						          lost messageText } ].
	self endTurn.
	(fields at: 1 ifAbsent: [ nil ]) = 'answer' ifTrue: [ ^ fields allButFirst ].
	^ aBlock value: ((fields at: 2 ifAbsent: [ nil ]) asString truncateTo: 200)
]

{ #category : 'private' }
TacPlayerMachine >> channelFrom: aSocket token: aString [
	"The connection of the host that shows aString, among those aSocket accepts, or nil when it does not come in time."

	| start limit |
	start := Time millisecondClockValue.
	limit := self class startingTimeLimit asMilliSeconds.
	[ (Time millisecondsSince: start) < limit ] whileTrue: [
			(aSocket waitForAcceptFor: (limit - (Time millisecondsSince: start) max: 0) / 1000) ifNotNil: [ :socket |
					| candidate |
					candidate := TacChannel on: socket maxFrameSize: self class maxRequestSize.
					(self does: candidate show: aString) ifTrue: [ ^ candidate ].
					candidate close ] ].
	^ nil
]

{ #category : 'private' }
TacPlayerMachine >> connect [
	"Start a host and wait until it connects with the token I gave it."

	| listener token |
	losses >= self class maxLosses ifTrue: [ ^ TacPlayerLost signal: 'lost its VM too many times' ].
	token := UUID new asString.
	listener := Socket newTCP.
	[
		listener listenOn: 0 backlogSize: 4 interface: NetNameResolver loopBackAddress.
		self startHostOn: listener localPort token: token.
		channel := self channelFrom: listener token: token ] ensure: [ listener destroy ].
	channel ifNil: [ self lose ]
]

{ #category : 'private' }
TacPlayerMachine >> does: aChannel show: aString [
	"Whether the first thing aChannel sends, within a second, is aString."

	^ [ (TacFields fieldsIn: (aChannel nextFrameWithin: 1000 ifNone: [ ^ false ]) ifBroken: [ #(  ) ]) = { aString } ]
		  on: Error
		  do: [ :error | error return: false ]
]

{ #category : 'playing' }
TacPlayerMachine >> endTurn [
	"Have the host stop the AI, and wait until it has. A host that does not say so in time is lost; the next turn starts another."

	channel ifNil: [ ^ self ].
	[
		| limit start |
		self send: (Message selector: #endTurn: argument: turnNumber).
		limit := self class endingTimeLimit asMilliSeconds.
		start := Time millisecondClockValue.
		[ (self nextRequestWithin: limit - (Time millisecondsSince: start) ifNone: [ self lose ]) = #( 'ready' ) ] whileFalse ]
		on: TacPlayerLost
		do: [ :lost | lost return ]
]

{ #category : 'initialization' }
TacPlayerMachine >> initialize [

	super initialize.
	battleNumber := 0.
	turnNumber := 0.
	losses := 0
]

{ #category : 'testing' }
TacPlayerMachine >> isRunning [
	"Whether a host is connected."

	^ channel isNotNil
]

{ #category : 'private' }
TacPlayerMachine >> lose [
	"Give up the host."

	losses := losses + 1.
	self stop.
	^ TacPlayerLost signal: 'lost its VM'
]

{ #category : 'private' }
TacPlayerMachine >> nextFieldsWithin: aNumber ifNone: aBlock [

	| frame |
	channel ifNil: [ ^ TacPlayerLost signal: 'lost its VM' ].
	frame := [ channel nextFrameWithin: aNumber ifNone: [ nil ] ]
		         on: Error
		         do: [ :error | ^ self lose ].
	frame ifNil: [ ^ aBlock value ].
	^ TacFields fieldsIn: frame ifBroken: [ self lose ]
]

{ #category : 'playing' }
TacPlayerMachine >> nextRequestWithin: aNumber ifNone: aBlock [
	"The fields of the next request of the turn, without the turn's number, or the value of aBlock when none came within aNumber milliseconds. A request left from an earlier turn is dropped."

	| start |
	start := Time millisecondClockValue.
	[
		| left fields |
		left := aNumber - (Time millisecondsSince: start).
		left < 0 ifTrue: [ ^ aBlock value ].
		fields := self nextFieldsWithin: left ifNone: [ ^ aBlock value ].
		(fields isNotEmpty and: [ fields first = turnNumber ]) ifTrue: [ ^ fields allButFirst ] ] repeat
]

{ #category : 'playing' }
TacPlayerMachine >> reply: aBattle [
	"Answer the AI's request with aBattle, the copy it may read now."

	self send: (Message selector: #reply: argument: aBattle)
]

{ #category : 'private' }
TacPlayerMachine >> send: aMessage [
	"Have the host receive aMessage."

	| bytes |
	channel ifNil: [ ^ TacPlayerLost signal: 'lost its VM' ].
	bytes := FLSerializer serializeToByteArray: aMessage.
	[ channel send: bytes ]
		on: Error
		do: [ :error | ^ self lose ]
]

{ #category : 'playing' }
TacPlayerMachine >> startBattle [
	"A new battle begins, or its draft. Its AIs are made anew, and its losses counted from 0."

	losses := 0.
	battleNumber := battleNumber + 1
]

{ #category : 'host' }
TacPlayerMachine >> startHostOn: aPort token: aString [
	"Have a host connect to aPort of this computer, with aString as its token (see TacPlayerHost class>>connectTo:token:). Do not wait for it."

	self subclassResponsibility
]

{ #category : 'playing' }
TacPlayerMachine >> startTurn: aRemoteTurn [
	"Have the host start aRemoteTurn, and start the host first when it does not run."

	turnNumber := turnNumber + 1.
	aRemoteTurn number: turnNumber battleNumber: battleNumber.
	channel ifNil: [ self connect ].
	self send: (Message selector: #play: argument: aRemoteTurn)
]

{ #category : 'playing' }
TacPlayerMachine >> stop [
	"End the host and what runs in it."

	channel ifNotNil: [ channel close ].
	channel := nil.
	self stopHost
]

{ #category : 'host' }
TacPlayerMachine >> stopHost [
	"Stop the host I started last, if it still runs, whatever it does."

	self subclassResponsibility
]
