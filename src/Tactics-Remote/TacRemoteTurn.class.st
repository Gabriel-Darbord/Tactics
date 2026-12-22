"
I am what the arena sends to a player's host to have an AI play a turn: the turn's number, which starts each request the AI sends back, the number of the battle, the copy of the battle the AI may read, the unit's name, the name of its AI's class, and how long it may think.
"
Class {
	#name : 'TacRemoteTurn',
	#superclass : 'Object',
	#instVars : [
		'number',
		'battleNumber',
		'battle',
		'unitName',
		'aiName',
		'thinkingTime'
	],
	#category : 'Tactics-Remote',
	#package : 'Tactics-Remote'
}

{ #category : 'instance creation' }
TacRemoteTurn class >> battle: aBattle unitName: aName aiName: anotherName thinkingTime: aDuration [
	"aBattle is the copy the AI may read."

	^ self new
		  setBattle: aBattle
		  unitName: aName
		  aiName: anotherName
		  thinkingTime: aDuration
]

{ #category : 'accessing' }
TacRemoteTurn >> aiName [

	^ aiName
]

{ #category : 'accessing' }
TacRemoteTurn >> battle [

	^ battle
]

{ #category : 'accessing' }
TacRemoteTurn >> battleNumber [

	^ battleNumber
]

{ #category : 'accessing' }
TacRemoteTurn >> number [

	^ number
]

{ #category : 'initialization' }
TacRemoteTurn >> number: anInteger battleNumber: anotherInteger [
	"The machine that sends me counts the turns and the battles."

	number := anInteger.
	battleNumber := anotherInteger
]

{ #category : 'initialization' }
TacRemoteTurn >> setBattle: aBattle unitName: aName aiName: anotherName thinkingTime: aDuration [

	battle := aBattle.
	unitName := aName.
	aiName := anotherName.
	thinkingTime := aDuration
]

{ #category : 'accessing' }
TacRemoteTurn >> thinkingTime [

	^ thinkingTime
]

{ #category : 'accessing' }
TacRemoteTurn >> unitName [

	^ unitName
]
