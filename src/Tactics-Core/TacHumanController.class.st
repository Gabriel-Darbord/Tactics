"
A person plays my unit. TacBattle>>play stops when my unit's turn comes; the person, through a view, sends actions to TacBattle>>apply:.
"
Class {
	#name : 'TacHumanController',
	#superclass : 'TacController',
	#category : 'Tactics-Core',
	#package : 'Tactics-Core'
}

{ #category : 'testing' }
TacHumanController >> isAutomatic [

	^ false
]

{ #category : 'playing' }
TacHumanController >> playTurnOf: aUnit in: aBattle [
	"A person plays through TacBattle>>apply:; TacBattle>>play never asks me."

	^ #(  )
]
