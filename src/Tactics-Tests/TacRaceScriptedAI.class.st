"
I play my turn with the block my class holds, then add 1 if the block did not end the turn. A test sets the block (playing:), so that it can name me: an AI that runs elsewhere is known by the name of its class.
"
Class {
	#name : 'TacRaceScriptedAI',
	#superclass : 'Object',
	#classInstVars : [
		'block'
	],
	#category : 'Tactics-Tests',
	#package : 'Tactics-Tests'
}

{ #category : 'accessing' }
TacRaceScriptedAI class >> block [

	^ block
]

{ #category : 'accessing' }
TacRaceScriptedAI class >> playing: aBlock [
	"aBlock takes the turn, or is nil once a test is over."

	block := aBlock
]

{ #category : 'playing' }
TacRaceScriptedAI >> playTurn: aTurn [

	self class block value: aTurn.
	aTurn add: 1
]
