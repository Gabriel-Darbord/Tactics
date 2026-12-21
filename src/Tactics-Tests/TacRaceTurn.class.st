"
I am what an AI of race to ten plays its turn through: it reads total, then sends add:, or say:.
"
Class {
	#name : 'TacRaceTurn',
	#superclass : 'Object',
	#instVars : [
		'unitName',
		'battle',
		'link'
	],
	#category : 'Tactics-Tests',
	#package : 'Tactics-Tests'
}

{ #category : 'instance creation' }
TacRaceTurn class >> unit: aName battle: aBattle link: aRunner [

	^ self new setUnitName: aName battle: aBattle link: aRunner
]

{ #category : 'acting' }
TacRaceTurn >> act: anAction [
	"Have the battle apply anAction. Any action ends the turn."

	link request: (Message selector: #apply: argument: anAction).
	TacTurnOver signal
]

{ #category : 'acting' }
TacRaceTurn >> add: aCount [

	self act: (TacRaceAdd unit: unitName count: aCount)
]

{ #category : 'acting' }
TacRaceTurn >> note: anObject at: aCell [
	"Post the note as it is, with no conversion to text: the tests check what the runner takes."

	link post: (Message selector: #note:at: arguments: {
				 anObject.
				 aCell })
]

{ #category : 'acting' }
TacRaceTurn >> say: aString [

	link post: (Message selector: #say: argument: aString)
]

{ #category : 'initialization' }
TacRaceTurn >> setUnitName: aName battle: aBattle link: aRunner [

	unitName := aName.
	battle := aBattle.
	link := aRunner
]

{ #category : 'reading' }
TacRaceTurn >> total [

	^ battle total
]
