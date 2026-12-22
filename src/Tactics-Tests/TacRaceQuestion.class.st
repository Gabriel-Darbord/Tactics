"
I am a question for a player's code (see TacPlayerMachine>>ask:within:ifFailed:). My selector says which of my answers it gives: count, fail, hang or oddities.
"
Class {
	#name : 'TacRaceQuestion',
	#superclass : 'Object',
	#instVars : [
		'selector'
	],
	#category : 'Tactics-Tests',
	#package : 'Tactics-Tests'
}

{ #category : 'instance creation' }
TacRaceQuestion class >> asking: aSelector [

	^ self new setSelector: aSelector
]

{ #category : 'answering' }
TacRaceQuestion >> answerKeeping: aDictionary [

	^ self perform: selector with: aDictionary
]

{ #category : 'answers' }
TacRaceQuestion >> count: aDictionary [
	"How many times I was asked in this battle."

	| count |
	count := (aDictionary at: self class ifAbsent: [ 0 ]) + 1.
	aDictionary at: self class put: count.
	^ { count }
]

{ #category : 'answers' }
TacRaceQuestion >> fail: aDictionary [

	self error: 'lost'
]

{ #category : 'answers' }
TacRaceQuestion >> hang: aDictionary [

	[ true ] whileTrue
]

{ #category : 'answers' }
TacRaceQuestion >> oddities: aDictionary [

	^ {
		  Object new.
		  1.5.
		  'x' }
]

{ #category : 'initialization' }
TacRaceQuestion >> setSelector: aSymbol [

	selector := aSymbol
]
