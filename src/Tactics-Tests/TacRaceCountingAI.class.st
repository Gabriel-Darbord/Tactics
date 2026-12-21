"
I add 1 each turn, and say how many turns I played: I remember them from one turn to the next.
"
Class {
	#name : 'TacRaceCountingAI',
	#superclass : 'Object',
	#instVars : [
		'turns'
	],
	#category : 'Tactics-Tests',
	#package : 'Tactics-Tests'
}

{ #category : 'initialization' }
TacRaceCountingAI >> initialize [

	super initialize.
	turns := 0
]

{ #category : 'playing' }
TacRaceCountingAI >> playTurn: aTurn [

	turns := turns + 1.
	aTurn say: 'my turn ' , turns printString.
	aTurn add: 1
]
