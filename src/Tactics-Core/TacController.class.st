"
I say who plays a unit. Each unit has its own controller; giving it another one switches it between a person and an AI.

An automatic controller plays a whole turn when TacBattle>>play asks it, through playTurnOf:in:, and answers the events, the AI's remarks among them. A person's controller is not automatic: the person plays through TacBattle>>apply:.
"
Class {
	#name : 'TacController',
	#superclass : 'Object',
	#category : 'Tactics-Core',
	#package : 'Tactics-Core'
}

{ #category : 'testing' }
TacController >> isAutomatic [
	"Whether TacBattle>>play may ask me for actions."

	^ self subclassResponsibility
]

{ #category : 'playing' }
TacController >> playTurnOf: aUnit in: aBattle [
	"Play the turn of aUnit, the current unit of aBattle, to its end. Answer the events. TacBattle>>play asks only automatic controllers."

	self subclassResponsibility
]
