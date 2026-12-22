"
I test TacReplay, TacBranch and debugged turns on race to ten (TacRaceBattle). ais holds the AI class of each unit, by name: changing it stands for a player changing their AI's code.
"
Class {
	#name : 'TacReplayTest',
	#superclass : 'TestCase',
	#instVars : [
		'ais'
	],
	#category : 'Tactics-Tests',
	#package : 'Tactics-Tests'
}

{ #category : 'running' }
TacReplayTest >> logOf: aRace [

	^ aRace log collect: [ :each | each printString ] as: Array
]

{ #category : 'running' }
TacReplayTest >> recordedRace [
	"The race of two perfect players, live from its start and played to its end: 2, 3, 6, 7, 10."

	| branch |
	branch := (self replayOf: #(  )) branchAt: 0.
	branch battle play.
	^ branch
]

{ #category : 'running' }
TacReplayTest >> replayOf: aRecord [
	"A replay of race to ten, whose units play the AIs of ais as they are when a battle starts."

	^ TacReplay record: aRecord starting: [ :controlling |
			  | race |
			  race := TacRaceBattle between: 'Ann' and: 'Bob'.
			  #( 'Ann' 'Bob' ) do: [ :each |
				  race control: each with: (controlling value: (TacAIController ai: (ais at: each) timeLimit: 200 milliSeconds)) ].
			  race ]
]

{ #category : 'running' }
TacReplayTest >> setUp [

	super setUp.
	ais := Dictionary new.
	ais
		at: 'Ann' put: TacRaceAI;
		at: 'Bob' put: TacRaceAI
]

{ #category : 'tests' }
TacReplayTest >> testABranchFollowsTheRecordAndNotesWhereAnAIPlaysOtherwiseNow [
	"Bob's code changed: he would now add 3, where he added 1. The battle still stands where the record says, and goes on with Bob's new code."

	| race branch |
	race := self recordedRace.
	ais at: 'Bob' put: TacRaceGreedyAI.
	branch := race replay branchAt: 4.
	self assert: branch battle total equals: 7.
	self assert: branch differences equals: {
			(2 -> 'Bob').
			(4 -> 'Bob') }.
	self assert: branch firstDifferences equals: { (2 -> 'Bob') }.
	branch battle playTurn.
	self assert: branch battle winner equals: 'Ann'.
	self assert: branch replay size equals: 5
]

{ #category : 'tests' }
TacReplayTest >> testABranchGoesOnLiveAndRecordsAllItsTurns [

	| race branch |
	race := self recordedRace.
	branch := race replay branchAt: 2.
	self assert: branch turn equals: 2.
	self assert: branch battle total equals: 3.
	self assertEmpty: branch differences.
	branch battle play.
	self assert: branch battle logString equals: race battle logString.
	self assert: branch replay size equals: 5
]

{ #category : 'tests' }
TacReplayTest >> testADebuggedTurnHasNoTimeLimitAndRunsInTheAIsProcess [
	"The block stands for the debugger: it runs where the AI does, and takes longer than the AI's 200 ms."

	| branch processName events |
	branch := self recordedRace replay branchAt: 2.
	branch debugNextTurnWith: [ :ai :turn |
			processName := Processor activeProcess name.
			(Delay forMilliseconds: 300) wait.
			ai playTurn: turn ].
	events := branch battle playTurn.
	self assert: processName equals: 'Ann''s AI'.
	self
		assert: (events collect: [ :each | each printString ] as: Array)
		equals: #( 'Ann: I leave a multiple of 4 to go' 'Ann: adds 3, total 6' ).
	self deny: (branch battle controllerOf: branch battle currentUnit) isDebuggingNextTurn
]

{ #category : 'tests' }
TacReplayTest >> testARebuiltBattleGoesOnToTheEndOfTheRecordWithoutTheAIs [

	| race battle |
	race := self recordedRace.
	ais at: 'Bob' put: TacRaceGreedyAI.
	battle := race replay battleAt: 2.
	battle play.
	self assert: battle logString equals: race battle logString
]

{ #category : 'tests' }
TacReplayTest >> testATurnThatActsOtherwiseKeepsWhatTheRecordShows [
	"Ann noted the total in the record; her code now adds 3 and notes nothing. Her first turn is played as recorded, notes included."

	| race branch events |
	ais at: 'Ann' put: TacRaceNotingAI.
	race := self recordedRace.
	ais at: 'Ann' put: TacRaceGreedyAI.
	branch := race replay branchAt: 2.
	self assert: branch differences equals: { (1 -> 'Ann') }.
	events := (branch replay battleAt: 0) playTurn.
	self
		assert: (events collect: [ :each | each printString ] as: Array)
		equals: #( 'Ann: 0 at (0@0)' 'Ann: noted' 'Ann: I leave a multiple of 4 to go' 'Ann: adds 2, total 2' )
]

{ #category : 'tests' }
TacReplayTest >> testAnAIRelivesTheRecordAndRemembersItsTurns [

	| race branch events |
	ais at: 'Ann' put: TacRaceCountingAI.
	race := self recordedRace.
	branch := race replay branchAt: 2.
	events := branch battle playTurn.
	self assert: (events collect: [ :each | each printString ] as: Array) equals: #( 'Ann: my turn 2' 'Ann: adds 1, total 3' ).
	self assertEmpty: branch differences
]

{ #category : 'tests' }
TacReplayTest >> testAnotherControllerPlaysOneTurnOfABranchThenTheAIsPlayOn [
	"Bob added 1 at turn 2. In the branch a greedy AI adds 3 there; Bob's own AI plays his next turns, and the record holds them all."

	| race branch bob own events again |
	race := self recordedRace.
	branch := race replay branchAt: 1.
	bob := branch battle currentUnit.
	own := branch battle controllerOf: bob.
	events := branch playNextTurnWith: (TacAIController ai: TacRaceGreedyAI timeLimit: 200 milliSeconds).
	self assert: events last printString equals: 'Bob: adds 3, total 5'.
	self assert: branch turn equals: 2.
	self assert: branch replay record last key equals: 'Bob'.
	self assert: (branch battle controllerOf: bob) identicalTo: own.
	branch battle play.
	self assert: branch battle isOver.
	again := branch replay branchAt: branch turn.
	self assert: again battle logString equals: branch battle logString.
	self assert: again firstDifferences equals: { (2 -> 'Bob') }
]

{ #category : 'tests' }
TacReplayTest >> testClosingTheDebuggerEndsTheTurn [
	"Closing the debugger terminates the AI's process: the battle does not wait for it."

	| branch events |
	branch := self recordedRace replay branchAt: 2.
	branch debugNextTurnWith: [ :ai :turn | Processor activeProcess terminate ].
	events := branch battle playTurn.
	self
		assert: (events collect: [ :each | each printString ] as: Array)
		equals: #( 'Ann: stopped: it failed: its process was terminated' 'Ann: adds 1, total 4' )
]

{ #category : 'tests' }
TacReplayTest >> testOnlyTheNextLiveTurnIsDebugged [
	"After Ann's first turn, Bob plays at total 2: his turn is debugged, and no other."

	| branch debugged |
	branch := self recordedRace replay branchAt: 1.
	debugged := OrderedCollection new.
	branch debugNextTurnWith: [ :ai :turn |
			debugged add: turn total.
			ai playTurn: turn ].
	branch battle play.
	self assert: debugged asArray equals: #( 2 )
]

{ #category : 'tests' }
TacReplayTest >> testTheBattleIsRebuiltAtAnyTurnOfTheRecord [

	| race replay |
	race := self recordedRace.
	replay := race replay.
	self assert: replay size equals: 5.
	self assert: (replay battleAt: 0) total equals: 0.
	self assert: (replay battleAt: 2) total equals: 3.
	self assert: (self logOf: (replay battleAt: 2)) equals: #( 'Ann: adds 2, total 2' 'Bob: adds 1, total 3' ).
	self assert: (replay battleAt: 5) winner equals: 'Ann'
]

{ #category : 'tests' }
TacReplayTest >> testTheDebuggerStopsBeforeTheAIPlaysAndProceedingLetsItPlay [
	"In an image with a debugger, the Halt opens it on debugTurnOf:with:, before the AI plays. A collection stands for the turn: the greedy AI only sends it add:."

	| turn stop |
	turn := OrderedCollection new.
	[ TacAIController debugTurnOf: TacRaceGreedyAI new with: turn ]
		on: Halt
		do: [ :halt |
				stop := halt signalerContext method.
				self assertEmpty: turn.
				halt resume ].
	self assert: stop equals: TacAIController class >> #debugTurnOf:with:.
	self assert: turn asArray equals: #( 3 )
]

{ #category : 'tests' }
TacReplayTest >> testWhatAnAIOnlyShowsIsNoDifferenceAndShowsAsItsCodeIsNow [
	"Ann's code now notes the total and says so before it adds: it acts the same. The branch keeps her new note and remark, from her first turn on."

	| race branch events |
	race := self recordedRace.
	ais at: 'Ann' put: TacRaceNotingAI.
	branch := race replay branchAt: 4.
	self assertEmpty: branch differences.
	events := (branch replay battleAt: 2) playTurn.
	self
		assert: (events collect: [ :each | each printString ] as: Array)
		equals: #( 'Ann: 3 at (3@0)' 'Ann: noted' 'Ann: I leave a multiple of 4 to go' 'Ann: adds 3, total 6' )
]
