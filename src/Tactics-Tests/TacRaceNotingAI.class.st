"
I play as TacRaceAI, and note the total on a cell before I add: I act the same, and show more.
"
Class {
	#name : 'TacRaceNotingAI',
	#superclass : 'TacRaceAI',
	#category : 'Tactics-Tests',
	#package : 'Tactics-Tests'
}

{ #category : 'playing' }
TacRaceNotingAI >> playTurn: aTurn [

	aTurn note: aTurn total printString at: aTurn total @ 0.
	aTurn say: 'noted'.
	super playTurn: aTurn
]
