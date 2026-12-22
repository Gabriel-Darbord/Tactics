"
I play one turn of an AI that runs elsewhere, through a TacPlayerMachine. I never load the AI's class: I know its name.

The machine gives me each request of the AI as fields. I make the message from them, with an action of a class the battle names, and then handle it as I do for an AI of this image: same checks, same transcript. The time I count is the time I wait for the machine.
"
Class {
	#name : 'TacRemoteRunner',
	#superclass : 'TacAIRunner',
	#instVars : [
		'machine',
		'aiName',
		'request',
		'problem'
	],
	#category : 'Tactics-Remote',
	#package : 'Tactics-Remote'
}

{ #category : 'instance creation' }
TacRemoteRunner class >> ai: aName on: aMachine unit: aUnit in: aBattle timeLimit: aDuration [
	"aName is the name of the AI's class."

	^ (self
		   aiBlock: [ self error: 'The AI runs elsewhere' ]
		   unit: aUnit
		   battle: aBattle
		   timeLimit: aDuration) setAIName: aName machine: aMachine
]

{ #category : 'private' }
TacRemoteRunner >> actionFrom: someFields [
	"The action that someFields describe: the name of its class, then its own fields. Nil when the battle takes no such action from an AI."

	| actionClass |
	actionClass := battle actionClassesForAIs
		               detect: [ :each | each name asString = (someFields at: 1 ifAbsent: [ nil ]) ]
		               ifNone: [ ^ nil ].
	^ [ actionClass fromFields: someFields allButFirst ]
		  on: Error
		  do: [ :error | error return: nil ]
]

{ #category : 'AI process' }
TacRemoteRunner >> endAI [

	machine endTurn
]

{ #category : 'private' }
TacRemoteRunner >> keepingProblemDo: aBlock [
	"When aBlock loses the player's host, keep why: it stops the AI at my next look (see problemWithin:)."

	aBlock
		on: TacPlayerLost
		do: [ :lost |
				problem := lost messageText.
				lost return ]
]

{ #category : 'AI process' }
TacRemoteRunner >> nextRequest [

	^ request
]

{ #category : 'AI process' }
TacRemoteRunner >> problemWithin: aNumber [

	self keepingProblemDo: [
			problem ifNil: [
					| fields |
					fields := machine nextRequestWithin: aNumber ifNone: [ ^ 'ran out of time' ].
					self takeFields: fields ] ].
	^ problem
]

{ #category : 'talking to the battle' }
TacRemoteRunner >> reply: aBattle [
	"Once the turn is over, the AI is stopped: it needs no reply."

	turnIsOn ifFalse: [ ^ self ].
	self keepingProblemDo: [ machine reply: aBattle ]
]

{ #category : 'initialization' }
TacRemoteRunner >> setAIName: aName machine: aMachine [

	aiName := aName.
	machine := aMachine
]

{ #category : 'AI process' }
TacRemoteRunner >> startAI [

	self keepingProblemDo: [
			machine startTurn: (TacRemoteTurn
					 battle: (battle copyForAIOf: unitName)
					 unitName: unitName
					 aiName: aiName
					 thinkingTime: thinkingTime) ]
]

{ #category : 'private' }
TacRemoteRunner >> takeFields: someFields [
	"Keep the request of the AI that someFields describe: a selector, then its arguments. The host itself sends 'problem' and why it stopped the AI. What makes no sense becomes a message I refuse (see copyOfRequest:)."

	| name arguments |
	name := someFields at: 1 ifAbsent: [ nil ].
	arguments := someFields allButFirst.
	name = 'problem' ifTrue: [
		^ problem := self copyOfText: (arguments at: 1 ifAbsent: [ nil ]) upTo: self class maxRemarkSize ifNotText: [ 'failed' ] ].
	name = #apply: asString ifTrue: [ arguments := { (self actionFrom: arguments) } ].
	request := Message
		           selector: (self class requests detect: [ :each | each asString = name ] ifNone: [ #unknown ])
		           arguments: arguments
]
