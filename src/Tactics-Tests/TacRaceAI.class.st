"
I play race to ten perfectly: I leave the total at 2, 6 or 10 when I can.
"
Class {
	#name : 'TacRaceAI',
	#superclass : 'Object',
	#category : 'Tactics-Tests',
	#package : 'Tactics-Tests'
}

{ #category : 'playing' }
TacRaceAI >> playTurn: aTurn [

	| left |
	left := 10 - aTurn total \\ 4.
	aTurn say: 'I leave a multiple of 4 to go'.
	aTurn add: (left = 0
			 ifTrue: [ 1 ]
			 ifFalse: [ left ])
]
