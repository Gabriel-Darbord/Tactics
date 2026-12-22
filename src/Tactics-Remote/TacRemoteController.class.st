"
An AI that runs on a TacPlayerMachine plays my units. I know it by the name of its class, which this image need not have.

	aMachine startBattle.
	battle control: 'Ann' with: (TacRemoteController ai: 'AnnsAI' on: aMachine)

Time limits, reserves, records and playbacks work as for an AI of this image. Its turns cannot be debugged from here.
"
Class {
	#name : 'TacRemoteController',
	#superclass : 'TacAIController',
	#instVars : [
		'machine'
	],
	#category : 'Tactics-Remote',
	#package : 'Tactics-Remote'
}

{ #category : 'instance creation' }
TacRemoteController class >> ai: aName on: aMachine [
	"The class named aName makes the AI of each unit, on aMachine."

	^ self
		  ai: aName
		  on: aMachine
		  timeLimit: self defaultTimeLimit
		  reserve: self defaultReserve
]

{ #category : 'instance creation' }
TacRemoteController class >> ai: aName on: aMachine timeLimit: aDuration reserve: anotherDuration [

	^ (self
		   making: [ self error: 'The AI runs elsewhere' ]
		   label: aName asString
		   timeLimit: aDuration
		   reserve: anotherDuration) setMachine: aMachine
]

{ #category : 'debugging' }
TacRemoteController >> debugNextTurnWith: aBlock [

	self error: 'An AI that runs elsewhere cannot be debugged from here'
]

{ #category : 'private' }
TacRemoteController >> newRunnerFor: aUnit in: aBattle [

	^ TacRemoteRunner
		  ai: label
		  on: machine
		  unit: aUnit
		  in: aBattle
		  timeLimit: timeLimit + (self reserveOf: aUnit)
]

{ #category : 'initialization' }
TacRemoteController >> setMachine: aMachine [

	machine := aMachine
]
