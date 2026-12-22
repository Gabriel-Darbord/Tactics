"
I am the link of an AI that plays a turn in its player's VM. Each message the AI sends becomes a list of fields in the outbox of my TacPlayerHost: the turn's number, the selector, then the arguments. An action becomes the name of its class and its fields.

The AI's process never writes to the socket itself: it may be stopped at any moment, and would leave half a frame behind.
"
Class {
	#name : 'TacPlayerLink',
	#superclass : 'TacLink',
	#instVars : [
		'turnNumber',
		'outbox',
		'isOver'
	],
	#category : 'Tactics-Remote',
	#package : 'Tactics-Remote'
}

{ #category : 'instance creation' }
TacPlayerLink class >> number: anInteger outbox: aSharedQueue [
	"anInteger starts each message I send: it is the turn's number, or the question's."

	^ self new setNumber: anInteger outbox: aSharedQueue
]

{ #category : 'initialization' }
TacPlayerLink >> aiBlock: aBlock thinkingTime: aDuration [
	"aBlock answers the AI that plays the turn. It runs in the AI's process."

	aiBlock := aBlock.
	thinkingTime := aDuration
]

{ #category : 'running' }
TacPlayerLink >> answer: aQuestion keeping: aDictionary [
	"Have the player's code answer aQuestion, in its process, and send the answer, or why there is none."

	| fields |
	fields := [ #( 'answer' ) , (aQuestion answerKeeping: aDictionary) ]
		          on: TacPlayerProcess failures
		          do: [ :error |
				          error return: {
						          'problem'.
						          ('failed: ' , (TacPlayerProcess descriptionOf: error)) } ].
	isOver ifFalse: [ self send: fields ]
]

{ #category : 'host' }
TacPlayerLink >> endTurn [
	"The arena ended the turn: what the AI still sends, as in its ensure blocks, is dropped."

	isOver := true
]

{ #category : 'private' }
TacPlayerLink >> fieldsOfArgumentsOf: aMessage [

	| action |
	aMessage selector = #apply: ifFalse: [ ^ aMessage arguments ].
	action := aMessage arguments first.
	(action isKindOf: TacAction) ifFalse: [ ^ #(  ) ].
	^ { action class name } , action fields
]

{ #category : 'talking to the battle' }
TacPlayerLink >> isTurnOver [

	^ isOver
]

{ #category : 'talking to the battle' }
TacPlayerLink >> post: aMessage [

	isOver ifFalse: [ self send: { aMessage selector } , (self fieldsOfArgumentsOf: aMessage) ]
]

{ #category : 'host' }
TacPlayerLink >> send: someFields [

	outbox nextPut: (TacFields bytesOf: { turnNumber } , someFields)
]

{ #category : 'initialization' }
TacPlayerLink >> setNumber: anInteger outbox: aSharedQueue [

	turnNumber := anInteger.
	outbox := aSharedQueue.
	isOver := false
]
