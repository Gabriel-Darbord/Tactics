"
I test TacBattle, its AIs and its replays on race to ten (TacRaceBattle), a game with no board.
"
Class {
	#name : 'TacRaceTest',
	#superclass : 'TestCase',
	#category : 'Tactics-Tests',
	#package : 'Tactics-Tests'
}

{ #category : 'running' }
TacRaceTest >> eventsOfATurnPlayedBy: aBlock [

	| race |
	race := self race.
	race control: 'Ann' with: (TacRaceBlockAI controllerOn: aBlock).
	^ race playTurn collect: [ :each | each printString ] as: Array
]

{ #category : 'running' }
TacRaceTest >> race [

	^ TacRaceBattle between: 'Ann' and: 'Bob'
]

{ #category : 'helpers' }
TacRaceTest >> slowController: aDuration reserve: anotherDuration [
	"A controller whose AI thinks for aDuration before it adds 1, with a time limit of 50 ms and a reserve of anotherDuration."

	^ TacAIController
		  making: [ TacRaceBlockAI on: [ :turn | (Delay forMilliseconds: aDuration asMilliSeconds) wait ] ]
		  label: 'Slow'
		  timeLimit: 50 milliSeconds
		  reserve: anotherDuration
]

{ #category : 'tests' }
TacRaceTest >> testAIsPlayUntilTheRaceEnds [
	"The first to play leaves 2, then 6, then reaches 10."

	| race events |
	race := self race.
	race control: 'Ann' with: (TacAIController ai: TacRaceAI).
	race control: 'Bob' with: (TacAIController ai: TacRaceAI).
	events := race play.
	self assert: race winner equals: 'Ann'.
	self
		assert: (race log collect: [ :each | each printString ] as: Array)
		equals: #( 'Ann: adds 2, total 2' 'Bob: adds 1, total 3' 'Ann: adds 3, total 6' 'Bob: adds 1, total 7' 'Ann: adds 3, total 10' ).
	self assert: (events count: [ :each | each printString = 'Ann: I leave a multiple of 4 to go' ]) equals: 3
]

{ #category : 'tests' }
TacRaceTest >> testANoteIsCutAndCountedAndShowsAsARemarkInAGameWithoutABoard [

	| events |
	events := self eventsOfATurnPlayedBy: [ :turn | 1 to: 150 do: [ :each | turn note: 'go to the corner' at: each @ 0 ] ].
	self assert: events size equals: TacAIRunner maxNotesPerTurn + 1.
	self assert: events first equals: 'Ann: go to the co at (1@0)'.
	self assert: events last equals: 'Ann: adds 1, total 1'
]

{ #category : 'tests' }
TacRaceTest >> testANoteMustBeTextOnACell [
	"A Text answers true to isString, but its class is not one of the system's strings: the runner would run its code to copy it."

	{
		42.
		'x' asText } do: [ :text |
			self
				assert: (self eventsOfATurnPlayedBy: [ :turn | turn note: text at: 1 @ 1 ]) first
				equals: 'Ann: stopped: it noted something that is not text' ].
	#( 'B4' nil ) , {
		(1.5 @ 2).
		(1 @ (2 raisedTo: 80)) } do: [ :cell |
			self
				assert: (self eventsOfATurnPlayedBy: [ :turn | turn note: 'x' at: cell ]) first
				equals: 'Ann: stopped: it noted on something that is not a cell' ]
]

{ #category : 'tests' }
TacRaceTest >> testAReplayPlaysTheSameRaceWithoutTheAIs [
	"Both units share the replay: their turns come in one stream."

	| race record replay controller |
	race := self race.
	record := OrderedCollection new.
	#( 'Ann' 'Bob' ) do: [ :each |
			race control: each with: ((TacAIController ai: TacRaceAI)
					 recordingIn: record;
					 yourself) ].
	race play.
	replay := self race.
	controller := TacReplayController of: record.
	#( 'Ann' 'Bob' ) do: [ :each | replay control: each with: controller ].
	replay play.
	self assert: replay winner equals: 'Ann'.
	self assert: replay logString equals: race logString
]

{ #category : 'tests' }
TacRaceTest >> testATurnMayThinkPastItsTimeLimitOnItsUnitsReserve [

	| race ann controller |
	race := self race.
	ann := race currentUnit.
	controller := self slowController: 150 milliSeconds reserve: 400 milliSeconds.
	race control: 'Ann' with: controller.
	self assert: (race playTurn collect: [ :each | each printString ] as: Array) equals: #( 'Ann: adds 1, total 1' ).
	self assert: (controller reserveOf: ann) < 350 milliSeconds.
	self assert: (controller reserveOf: ann) > 150 milliSeconds
]

{ #category : 'tests' }
TacRaceTest >> testATurnThatSpendsItsUnitsReserveIsStoppedAndLeavesNoReserve [

	| race ann controller |
	race := self race.
	ann := race currentUnit.
	controller := self slowController: 2 seconds reserve: 100 milliSeconds.
	race control: 'Ann' with: controller.
	self assert: race playTurn first printString equals: 'Ann: stopped: it ran out of time'.
	self assert: (controller reserveOf: ann) equals: Duration zero
]

{ #category : 'tests' }
TacRaceTest >> testATurnWithinItsTimeLimitKeepsTheWholeReserve [

	| race ann controller |
	race := self race.
	ann := race currentUnit.
	controller := self slowController: 0 milliSeconds reserve: 400 milliSeconds.
	race control: 'Ann' with: controller.
	race playTurn.
	self assert: (controller reserveOf: ann) equals: 400 milliSeconds
]

{ #category : 'tests' }
TacRaceTest >> testAnAIThatSendsAnActionOfItsOwnIsStopped [

	| race events |
	race := self race.
	race control: 'Ann' with: (TacAIController ai: TacRaceCheatAI).
	events := race playTurn.
	self
		assert: (events collect: [ :each | each printString ])
		equals: #( 'Ann: stopped: it sent an action the battle does not know' 'Ann: adds 1, total 1' ).
	self assert: race total equals: 1
]

{ #category : 'tests' }
TacRaceTest >> testAnIllegalActionIsRejectedAndChangesNothing [

	| race |
	race := self race.
	self
		assert: ((race apply: (TacRaceAdd unit: 'Bob' count: 2)) collect: [ :each | each reason ])
		equals: #( 'it is not the turn of Bob' ).
	self
		assert: ((race apply: (TacRaceAdd unit: 'Ann' count: 4)) collect: [ :each | each reason ])
		equals: #( 'a turn adds 1, 2 or 3' ).
	self assert: race total equals: 0.
	self assertEmpty: race log
]

{ #category : 'tests' }
TacRaceTest >> testApplyAnswersTheEventsAndKeepsThemInTheLog [

	| race events |
	race := self race.
	events := race apply: (TacRaceAdd unit: 'Ann' count: 2).
	self assert: (events collect: [ :each | each printString ]) equals: #( 'Ann: adds 2, total 2' ).
	self assert: race log asArray equals: events.
	self assert: race total equals: 2.
	self assert: race currentUnit name equals: 'Bob'
]

{ #category : 'tests' }
TacRaceTest >> testEachUnitKeepsWhatIsLeftOfItsReserveFromTurnToTurn [
	"Each turn thinks for 200 ms, 150 past its time limit. Ann's first turn leaves her about 100 ms of her 250. Bob still has his 250 for his. Ann's second turn runs out of time."

	| race controller |
	race := self race.
	controller := self slowController: 200 milliSeconds reserve: 250 milliSeconds.
	#( 'Ann' 'Bob' ) do: [ :each | race control: each with: controller ].
	self assert: race playTurn first printString equals: 'Ann: adds 1, total 1'.
	self assert: race playTurn first printString equals: 'Bob: adds 1, total 2'.
	self assert: race playTurn first printString equals: 'Ann: stopped: it ran out of time'
]

{ #category : 'tests' }
TacRaceTest >> testNotesPastTheLimitStayOutOfTheRecordAndATextIsCutAsItIsTaken [

	| race record notes |
	race := self race.
	record := OrderedCollection new.
	race
		control: 'Ann'
		with:
			((TacRaceBlockAI controllerOn: [ :turn | 1 to: 150 do: [ :each | turn note: (String new: 1000 withAll: $a) at: each @ 0 ] ])
				 recordingIn: record;
				 yourself).
	race playTurn.
	notes := record first value select: [ :each | each selector = #note:at: ].
	self assert: notes size equals: TacAIRunner maxNotesPerTurn.
	self assert: notes first arguments first size equals: TacAIRunner maxNoteSize
]

{ #category : 'tests' }
TacRaceTest >> testOutsideApplyTheBattleIsReadOnly [

	| race |
	race := self race.
	self should: [ race add: 9 by: 'Ann' ] raise: ModificationForbidden.
	self should: [ race currentUnit setName: 'Eve' ] raise: ModificationForbidden.
	self assert: race total equals: 0.
	self assert: race currentUnit name equals: 'Ann'
]

{ #category : 'tests' }
TacRaceTest >> testWhatIsForeseenIsWhatWouldHappenAndChangesNothing [

	| race foreseen |
	race := self race.
	foreseen := race foresee: (TacRaceAdd unit: 'Ann' count: 2).
	self assert: race total equals: 0.
	self assertEmpty: race log.
	self assert: race currentUnit name equals: 'Ann'.
	self
		assert: (foreseen collect: [ :each | each printString ])
		equals: ((race apply: (TacRaceAdd unit: 'Ann' count: 2)) collect: [ :each | each printString ])
]
