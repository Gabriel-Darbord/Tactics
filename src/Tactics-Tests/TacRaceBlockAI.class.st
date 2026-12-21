"
I play my turn with a block that takes the turn, then add 1 if the block did not end the turn.
"
Class {
	#name : 'TacRaceBlockAI',
	#superclass : 'Object',
	#instVars : [
		'block'
	],
	#category : 'Tactics-Tests',
	#package : 'Tactics-Tests'
}

{ #category : 'instance creation' }
TacRaceBlockAI class >> controllerOn: aBlock [
	"A controller whose AI plays with aBlock."

	^ TacAIController making: [ self on: aBlock ] label: 'Block AI' timeLimit: 200 milliSeconds
]

{ #category : 'instance creation' }
TacRaceBlockAI class >> on: aBlock [

	^ self new setBlock: aBlock
]

{ #category : 'playing' }
TacRaceBlockAI >> playTurn: aTurn [

	block value: aTurn.
	aTurn add: 1
]

{ #category : 'initialization' }
TacRaceBlockAI >> setBlock: aBlock [

	block := aBlock
]
