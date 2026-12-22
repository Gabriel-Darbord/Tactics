"
I test race to ten played by AIs that run elsewhere, over a socket. Most tests keep the player's host in this image (TacLoopbackMachine); the last ones start a real VM on a copy of it.
"
Class {
	#name : 'TacRemoteTest',
	#superclass : 'TestCase',
	#instVars : [
		'machine',
		'directory'
	],
	#category : 'Tactics-Tests',
	#package : 'Tactics-Tests'
}

{ #category : 'helpers' }
TacRemoteTest >> ask: aSelector [

	^ machine ask: (TacRaceQuestion asking: aSelector) within: 200 milliSeconds ifFailed: [ :reason | reason ]
]

{ #category : 'helpers' }
TacRemoteTest >> controllerWith: aName [

	machine startBattle.
	^ TacRemoteController
		  ai: aName
		  on: machine
		  timeLimit: 500 milliSeconds
		  reserve: Duration zero
]

{ #category : 'helpers' }
TacRemoteTest >> eventsOfATurnIn: aRace [

	^ aRace playTurn collect: [ :each | each printString ] as: Array
]

{ #category : 'helpers' }
TacRemoteTest >> eventsOfATurnPlayedBy: aBlock [

	TacRaceScriptedAI playing: aBlock.
	^ self eventsOfATurnIn: (self raceWith: 'TacRaceScriptedAI')
]

{ #category : 'helpers' }
TacRemoteTest >> raceWith: aName [
	"A new race where the AI of the class named aName plays Ann, on my machine. A turn may take half a second."

	| race |
	race := TacRaceBattle between: 'Ann' and: 'Bob'.
	race control: 'Ann' with: (self controllerWith: aName).
	^ race
]

{ #category : 'running' }
TacRemoteTest >> setUp [

	super setUp.
	machine := TacLoopbackMachine new
]

{ #category : 'running' }
TacRemoteTest >> tearDown [

	machine stop.
	TacRaceScriptedAI playing: nil.
	directory ifNotNil: [ directory ensureDeleteAll ].
	super tearDown
]

{ #category : 'tests - bad hosts' }
TacRemoteTest >> testAHostThatFloodsTheArenaRunsOutOfTime [
	"It says something for another turn, again and again. The arena drops it all, and gives up the host, which never says it is ready."

	machine := TacScriptedMachine talking: [ :channel | [ channel send: (TacFields bytesOf: #( 0 'say:' 'hello' )) ] repeat ].
	self
		assert: (self eventsOfATurnIn: (self raceWith: 'TacRaceAI'))
		equals: #( 'Ann: stopped: it ran out of time' 'Ann: adds 1, total 1' ).
	self deny: machine isRunning
]

{ #category : 'tests - bad hosts' }
TacRemoteTest >> testAHostThatGoesAwayIsReplacedThreeTimesInABattle [
	"Each turn ends, with 1 added. Another battle counts from 0 again."

	| race |
	machine := TacScriptedMachine talking: [ :channel | channel close ].
	race := self raceWith: 'TacRaceAI'.
	race control: 'Bob' with: (race controllerOf: race currentUnit).
	3 timesRepeat: [ self assert: ((self eventsOfATurnIn: race) first endsWith: ': stopped: it lost its VM') ].
	self assert: (self eventsOfATurnIn: race) equals: #( 'Bob: stopped: it lost its VM too many times'
	   'Bob: adds 1, total 4' ).
	self assert: machine starts equals: 3.
	self assert: (self eventsOfATurnIn: (self raceWith: 'TacRaceAI')) first equals: 'Ann: stopped: it lost its VM'.
	self assert: machine starts equals: 4
]

{ #category : 'tests - bad hosts' }
TacRemoteTest >> testAHostThatNeverSaysItIsReadyIsLost [
	"The turn counts all the same: the AI was done."

	machine := TacScriptedMachine talking: [ :channel |
			           channel nextFrameWithin: 5000 ifNone: [ ].
			           channel send: (TacFields bytesOf: #( 1 'done' )).
			           Semaphore new wait ].
	self assert: (self eventsOfATurnIn: (self raceWith: 'TacRaceAI')) equals: #( 'Ann: adds 1, total 1' ).
	self deny: machine isRunning
]

{ #category : 'tests - bad hosts' }
TacRemoteTest >> testAHostThatSendsWhatIsNoRequestIsLost [
	"Bytes that are no fields, and a frame longer than a request may be. The machine takes neither, and the turn ends."

	{
		#[ 9 9 9 ].
		(ByteArray new: TacPlayerMachine maxRequestSize + 1) } do: [ :bytes |
			machine := TacScriptedMachine talking: [ :channel |
					           channel send: bytes.
					           channel nextFrameWithin: 5000 ifNone: [ ].
					           channel nextFrameWithin: 5000 ifNone: [ ] ].
			self assert: (self eventsOfATurnIn: (self raceWith: 'TacRaceAI')) first equals: 'Ann: stopped: it lost its VM'.
			self deny: machine isRunning ]
]

{ #category : 'tests - bad hosts' }
TacRemoteTest >> testAHostWithAnotherTokenIsNotTaken [

	machine := TacScriptedMachine hosting: [ :port :token |
		           (TacScriptedMachine channelTo: port) send: (TacFields bytesOf: #( 'guess' )) ].
	self assert: (self eventsOfATurnIn: (self raceWith: 'TacRaceAI')) first equals: 'Ann: stopped: it lost its VM'.
	self deny: machine isRunning
]

{ #category : 'tests - questions' }
TacRemoteTest >> testAQuestionIsAnsweredWithFieldsAndKeepsWhatItNeedsForTheBattle [

	machine startBattle.
	self assert: (self ask: #count:) equals: #( 1 ).
	self assert: (self ask: #count:) equals: #( 2 ).
	self assert: (self ask: #oddities:) equals: #( nil nil 'x' ).
	machine startBattle.
	self assert: (self ask: #count:) equals: #( 1 )
]

{ #category : 'tests - questions' }
TacRemoteTest >> testAQuestionWithoutAnAnswerGivesTheReason [

	machine startBattle.
	self assert: (self ask: #fail:) equals: 'failed: Error: lost'.
	self assert: (self ask: #hang:) equals: 'ran out of time'.
	self assert: machine starts equals: 1.
	machine := TacScriptedMachine talking: [ :channel | channel close ].
	self assert: (self ask: #count:) equals: 'lost its VM'
]

{ #category : 'tests - VM' }
TacRemoteTest >> testARaceInAVMOfItsOwnIsTheSame [

	| here there controller |
	self useAVM.
	machine startBattle.
	here := TacRaceBattle between: 'Ann' and: 'Bob'.
	there := TacRaceBattle between: 'Ann' and: 'Bob'.
	controller := TacRemoteController ai: 'TacRaceNotingAI' on: machine.
	#( 'Ann' 'Bob' ) do: [ :each |
			here control: each with: (TacAIController ai: TacRaceNotingAI).
			there control: each with: controller ].
	self assert: (there play collect: [ :each | each printString ]) equals: (here play collect: [ :each | each printString ])
]

{ #category : 'tests' }
TacRemoteTest >> testARaceIsTheSameAsWithAIsOfThisImage [

	| here there record controller |
	here := TacRaceBattle between: 'Ann' and: 'Bob'.
	there := TacRaceBattle between: 'Ann' and: 'Bob'.
	record := OrderedCollection new.
	controller := (self controllerWith: 'TacRaceNotingAI')
		              recordingIn: record;
		              yourself.
	#( 'Ann' 'Bob' ) do: [ :each |
			here control: each with: (TacAIController ai: TacRaceNotingAI).
			there control: each with: controller ].
	self assert: (there play collect: [ :each | each printString ]) equals: (here play collect: [ :each | each printString ]).
	self assert: there logString equals: here logString.
	self assert: record size equals: 5.
	self assert: machine starts equals: 1
]

{ #category : 'tests' }
TacRemoteTest >> testARequestOfAnEarlierTurnIsDropped [

	| race |
	machine := TacScriptedMachine talking: [ :channel |
			           | wait |
			           wait := [ channel nextFrameWithin: 5000 ifNone: [ self error: 'nothing came' ] ].
			           wait value.
			           channel send: (TacFields bytesOf: #( 0 'say:' 'too late' )).
			           channel send: (TacFields bytesOf: #( 1 'say:' 'in time' )).
			           channel send: (TacFields bytesOf: #( 1 'done' )).
			           wait value.
			           channel send: (TacFields bytesOf: #( 1 'ready' )).
			           wait value ].
	race := self raceWith: 'TacRaceAI'.
	self assert: (self eventsOfATurnIn: race) equals: #( 'Ann: in time' 'Ann: adds 1, total 1' ).
	self assert: machine isRunning
]

{ #category : 'tests' }
TacRemoteTest >> testAnAIRemembersItsTurnsForOneBattle [

	| race |
	race := self raceWith: 'TacRaceCountingAI'.
	race control: 'Bob' with: (TacAIController ai: TacRaceGreedyAI).
	self assert: (self eventsOfATurnIn: race) first equals: 'Ann: my turn 1'.
	race playTurn.
	self assert: (self eventsOfATurnIn: race) first equals: 'Ann: my turn 2'.
	self assert: (self eventsOfATurnIn: (self raceWith: 'TacRaceCountingAI')) first equals: 'Ann: my turn 1'.
	self assert: machine starts equals: 1
]

{ #category : 'tests - VM' }
TacRemoteTest >> testAnAIThatKillsItsVMGetsAnotherAndThisImageGoesOn [
	"The block is in the copy too: only the VM quits."

	| race |
	TacRaceScriptedAI playing: [ :turn | turn total = 0 ifTrue: [ Smalltalk exitFailure ] ].
	self useAVM.
	machine startBattle.
	race := TacRaceBattle between: 'Ann' and: 'Bob'.
	#( 'Ann' 'Bob' ) do: [ :each |
		race control: each with: (TacRemoteController ai: 'TacRaceScriptedAI' on: machine) ].
	self assert: (self eventsOfATurnIn: race) equals: #( 'Ann: stopped: it lost its VM' 'Ann: adds 1, total 1' ).
	self assert: (self eventsOfATurnIn: race) equals: #( 'Bob: adds 1, total 2' )
]

{ #category : 'tests' }
TacRemoteTest >> testAnAIThatNeverEndsIsStoppedAndItsHostGoesOn [

	self
		assert: (self eventsOfATurnPlayedBy: [ :turn | [ true ] whileTrue ])
		equals: #( 'Ann: stopped: it ran out of time' 'Ann: adds 1, total 1' ).
	self assert: (self eventsOfATurnIn: (self raceWith: 'TacRaceGreedyAI')) equals: #( 'Ann: adds 3, total 3' ).
	self assert: machine starts equals: 1
]

{ #category : 'tests' }
TacRemoteTest >> testAnErrorOrAMissingClassStopsTheAIAndSaysWhy [

	self
		assert: (self eventsOfATurnPlayedBy: [ :turn | self error: 'lost' ])
		equals: #( 'Ann: stopped: it failed: Error: lost' 'Ann: adds 1, total 1' ).
	self
		assert: (self eventsOfATurnIn: (self raceWith: 'TacNoSuchAI')) first
		equals: 'Ann: stopped: it failed: Error: there is no class TacNoSuchAI'
]

{ #category : 'tests' }
TacRemoteTest >> testTheRecordOfARemoteAIPlaysAgainWithoutIt [

	| race record replay |
	race := self raceWith: 'TacRaceAI'.
	record := OrderedCollection new.
	(race controllerOf: race currentUnit) recordingIn: record.
	race playTurn.
	replay := TacRaceBattle between: 'Ann' and: 'Bob'.
	TacAIRunner replay: record first value of: replay currentUnit in: replay.
	self assert: replay logString equals: race logString
]

{ #category : 'tests' }
TacRemoteTest >> testWhatABattleDoesNotTakeStopsTheAIAsItDoesHere [

	self
		assert: (self eventsOfATurnPlayedBy: [ :turn | turn act: 42 ]) first
		equals: 'Ann: stopped: it sent an action the battle does not know'.
	self
		assert: (self eventsOfATurnPlayedBy: [ :turn | turn act: (TacRaceAdd unit: 'Ann' count: 1.5) ]) first
		equals: 'Ann: stopped: it sent an action the battle does not know'.
	self
		assert: (self eventsOfATurnPlayedBy: [ :turn | turn say: 42 ]) first
		equals: 'Ann: stopped: it said something that is not text'.
	self
		assert: (self eventsOfATurnPlayedBy: [ :turn | turn note: 'x' at: 1.5 @ 2 ]) first
		equals: 'Ann: stopped: it noted on something that is not a cell'
]

{ #category : 'helpers' }
TacRemoteTest >> useAVM [
	"Have my machine be a VM that runs a copy of this image as it is now. The copy takes a fifth of a second to make, and the VM as long to start."

	OSPlatform current isWindows ifTrue: [ self skip: 'A player''s VM starts on macOS and Linux only' ].
	directory := FileReference newTempFilePrefix: 'tactics' suffix: ''.
	directory ensureCreateDirectory.
	machine := TacPlayerVM image: (TacPlayerVM copyThisImageTo: directory / 'player.image')
]
