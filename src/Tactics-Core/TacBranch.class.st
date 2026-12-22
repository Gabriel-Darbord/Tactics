"
I am a fight that left its record at a turn and goes on live (TacReplay>>branchAt:). My battle stands at that turn, its AIs having relived the turns before. My replay's record holds those turns, then each turn my battle plays. My differences say, as turn number -> unit name, where an AI would have played otherwise than the record: its code changed since.
"
Class {
	#name : 'TacBranch',
	#superclass : 'Object',
	#instVars : [
		'battle',
		'replay',
		'differences'
	],
	#category : 'Tactics-Core',
	#package : 'Tactics-Core'
}

{ #category : 'instance creation' }
TacBranch class >> battle: aBattle replay: aReplay differences: someDifferences [

	^ self new setBattle: aBattle replay: aReplay differences: someDifferences
]

{ #category : 'accessing' }
TacBranch >> battle [
	"The battle that goes on live."

	^ battle
]

{ #category : 'debugging' }
TacBranch >> debugNextTurnWith: aBlock [
	"Play the next turn of my battle under a debugger: aBlock plays it, in its AI's process, given the AI and the turn (see TacAIController>>debugNextTurnWith:)."

	(battle controllerOf: battle currentUnit) debugNextTurnWith: aBlock
]

{ #category : 'accessing' }
TacBranch >> differences [
	"Where an AI would have played otherwise than the record, as turn number -> unit name, in order."

	^ differences
]

{ #category : 'accessing' }
TacBranch >> firstDifferences [
	"The first turn each AI would have played otherwise than the record, as turn number -> unit name, in order."

	| firsts |
	firsts := OrderedCollection new.
	differences do: [ :each | (firsts anySatisfy: [ :first | first value = each value ]) ifFalse: [ firsts add: each ] ].
	^ firsts asArray
]

{ #category : 'playing' }
TacBranch >> playNextTurnWith: aController [
	"Have aController, a TacAIController, play the next turn of my battle in place of the unit's own AI, which knows nothing of it. My replay records it as any turn. Answer the events."

	| unit own |
	unit := battle currentUnit.
	own := battle controllerOf: unit.
	aController recordingIn: replay record.
	battle control: unit name with: aController.
	^ [ battle playTurn ] ensure: [ battle control: unit name with: own ]
]

{ #category : 'accessing' }
TacBranch >> replay [
	"The replay of my battle: its record grows as my battle plays."

	^ replay
]

{ #category : 'initialization' }
TacBranch >> setBattle: aBattle replay: aReplay differences: someDifferences [

	battle := aBattle.
	replay := aReplay.
	differences := someDifferences
]

{ #category : 'accessing' }
TacBranch >> turn [
	"How many turns my battle has played."

	^ replay size
]
