"
An AI written in Pharo plays my units: a new AI for each unit, made at its first turn and kept for the whole battle.

	battle control: 'Ann' with: (TacAIController ai: MyAI).
	battle control: 'Ben' with: (TacAIController making: [ MyAI new boldness: 3 ] label: 'Bold MyAI')

Each turn runs through a TacAIRunner, within my time limit. A turn may run past it by drawing on its unit's reserve, which lasts the whole battle; what a turn takes past the limit comes off the reserve. Given a time limit and no reserve, a turn never runs past its limit. My maker block runs in the AI's process, like the rest of its code. An AI answers playTurn:, given the turn object of the battle.

Following a playback (following:), the AI first relives the recorded turns: it plays each on a copy of the battle, so that it keeps the notes it took then, and the battle takes the recorded turn. debugNextTurnWith: runs the next live turn under a debugger; a turn under a debugger takes nothing from the reserve.

A TacRemoteController plays units with AIs of another VM.
"
Class {
	#name : 'TacAIController',
	#superclass : 'TacController',
	#instVars : [
		'ais',
		'timeLimit',
		'maker',
		'label',
		'record',
		'playback',
		'debugging',
		'reserve',
		'reserves'
	],
	#category : 'Tactics-Core',
	#package : 'Tactics-Core'
}

{ #category : 'instance creation' }
TacAIController class >> ai: anAIClass [

	^ self making: [ anAIClass new ] label: anAIClass name
]

{ #category : 'instance creation' }
TacAIController class >> ai: anAIClass timeLimit: aDuration [
	"A controller whose AI, a new anAIClass for each unit, may think aDuration in each turn, with no reserve."

	^ self making: [ anAIClass new ] label: anAIClass name timeLimit: aDuration
]

{ #category : 'debugging' }
TacAIController class >> debugTurnOf: anAI with: aTurn [
	"Stop in the debugger, in the AI's process, before anAI plays aTurn. Step Over, then Into the next line, to follow it."

	Halt signal: ('{1} is about to play its turn: Step Over, then Into, to follow it' format: { anAI class name }).
	^ anAI playTurn: aTurn
]

{ #category : 'rules' }
TacAIController class >> defaultReserve [
	"How long an AI may think past its turns' time limit, over a whole battle."

	^ 5 seconds
]

{ #category : 'rules' }
TacAIController class >> defaultTimeLimit [
	"How long an AI may think in one turn."

	^ 1 second
]

{ #category : 'instance creation' }
TacAIController class >> making: aBlock label: aString [
	"aBlock answers a new AI. It runs in the AI's process."

	^ self
		  making: aBlock
		  label: aString
		  timeLimit: self defaultTimeLimit
		  reserve: self defaultReserve
]

{ #category : 'instance creation' }
TacAIController class >> making: aBlock label: aString timeLimit: aDuration [
	"aBlock answers a new AI. Its turns never run past aDuration."

	^ self
		  making: aBlock
		  label: aString
		  timeLimit: aDuration
		  reserve: Duration zero
]

{ #category : 'instance creation' }
TacAIController class >> making: aBlock label: aString timeLimit: aDuration reserve: anotherDuration [
	"aBlock answers a new AI. Each turn may take aDuration, and more from its unit's reserve of anotherDuration for the battle."

	^ self new
		  setMaker: aBlock
		  label: aString
		  timeLimit: aDuration
		  reserve: anotherDuration
]

{ #category : 'private' }
TacAIController >> charge: aUnit for: aDuration [
	"A turn of aUnit's AI took aDuration: what it took past the time limit comes off its reserve."

	reserves at: aUnit name put: ((self reserveOf: aUnit) - (aDuration - timeLimit max: Duration zero) max: Duration zero)
]

{ #category : 'debugging' }
TacAIController >> debugNextTurnWith: aBlock [
	"Play the next turn the AI plays for real under a debugger: aBlock plays it, in the AI's process, given the AI and the turn, and the turn has no time limit to speak of (see TacAIRunner>>debugWith:)."

	debugging := aBlock
]

{ #category : 'initialization' }
TacAIController >> following: aPlayback [
	"Play the turns of aPlayback first. Each time, the AI plays the turn on a copy of the battle, so that it lives through it and keeps the notes it took then, but the battle takes the recorded turn. Once aPlayback is used up, the AI plays for real. Units of a battle share aPlayback, so that it keeps the order of their turns."

	playback := aPlayback
]

{ #category : 'testing' }
TacAIController >> isAutomatic [

	^ true
]

{ #category : 'testing' }
TacAIController >> isDebuggingNextTurn [

	^ debugging isNotNil
]

{ #category : 'accessing' }
TacAIController >> label [
	"What plays my units, for a person to read."

	^ label
]

{ #category : 'private' }
TacAIController >> newRunnerFor: aUnit in: aBattle [

	^ TacAIRunner
		  aiBlock: [ ais at: aUnit name ifAbsentPut: maker ]
		  unit: aUnit
		  battle: aBattle
		  timeLimit: timeLimit + (self reserveOf: aUnit)
]

{ #category : 'playing' }
TacAIController >> playLiveTurnOf: aUnit in: aBattle [
	"Play the turn with the AI. A turn under a debugger takes nothing from the reserve."

	| runner events |
	runner := self newRunnerFor: aUnit in: aBattle.
	debugging
		ifNil: [
				events := runner run.
				self charge: aUnit for: runner timeTaken ]
		ifNotNil: [ :block |
				debugging := nil.
				runner debugWith: block.
				events := runner run ].
	record add: aUnit name -> runner transcript.
	^ events
]

{ #category : 'playing' }
TacAIController >> playTurnOf: aUnit in: aBattle [
	"Let the AI of aUnit play its turn. The AI is made at its first turn, in its own process like the rest of its code. While I follow a playback, it relives the recorded turn instead (see following:)."

	playback atEnd ifFalse: [ ^ self reliveTurnOf: aUnit in: aBattle ].
	^ self playLiveTurnOf: aUnit in: aBattle
]

{ #category : 'printing' }
TacAIController >> printOn: aStream [

	aStream nextPutAll: label
]

{ #category : 'initialization' }
TacAIController >> recordingIn: aCollection [
	"Add to aCollection, for each turn I play, the unit's name and the messages the turn was played with, as an association: TacReplayController plays them again. Units of a battle share aCollection, so that it keeps the order of their turns."

	record := aCollection
]

{ #category : 'playing' }
TacAIController >> reliveTurnOf: aUnit in: aBattle [
	"Let the AI play its turn on a copy of aBattle, so that it lives through it, then play the turn on aBattle. When the AI acted as the record says, its turn is played as it is now, so that the remarks and notes its code makes now show. Otherwise the recorded turn is played, and the playback notes a difference. The turn takes from the reserve as it did live."

	| recorded runner turn |
	recorded := playback nextTurnOf: aUnit.
	runner := self newRunnerFor: aUnit in: aBattle copy.
	runner run.
	self charge: aUnit for: runner timeTaken.
	turn := (TacAIRunner transcript: runner transcript matches: recorded)
		        ifTrue: [ runner transcript asArray ]
		        ifFalse: [
				        playback noteDifferenceOf: aUnit name.
				        recorded ].
	record add: aUnit name -> turn.
	^ TacAIRunner replay: turn of: aUnit in: aBattle
]

{ #category : 'accessing' }
TacAIController >> reserve [
	"How long each unit's AI may think past its turns' time limit, over the whole battle."

	^ reserve
]

{ #category : 'accessing' }
TacAIController >> reserveOf: aUnit [
	"What is left of the reserve of aUnit's AI."

	^ reserves at: aUnit name ifAbsent: [ reserve ]
]

{ #category : 'initialization' }
TacAIController >> setMaker: aBlock label: aString timeLimit: aDuration reserve: anotherDuration [

	maker := aBlock.
	label := aString.
	timeLimit := aDuration.
	reserve := anotherDuration.
	reserves := Dictionary new.
	ais := Dictionary new.
	record := OrderedCollection new.
	playback := TacPlayback on: #(  )
]

{ #category : 'accessing' }
TacAIController >> timeLimit [
	"How long the AI may think in one turn."

	^ timeLimit
]
