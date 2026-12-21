"
I read a battle's record turn by turn, for the controllers that play it again. A record holds, for each turn, the unit's name and the messages its turn was played with, as an association (see TacAIController>>recordingIn:). All the units of a battle share me, as their turns come in one stream.

An AI that relives the record (TacAIController>>following:) notes here the turns where it would have played otherwise.
"
Class {
	#name : 'TacPlayback',
	#superclass : 'Object',
	#instVars : [
		'record',
		'position',
		'differences'
	],
	#category : 'Tactics-Core',
	#package : 'Tactics-Core'
}

{ #category : 'instance creation' }
TacPlayback class >> on: aRecord [
	"aRecord holds, for each turn, the unit's name and the messages of its turn, as an association."

	^ self new setRecord: aRecord
]

{ #category : 'testing' }
TacPlayback >> atEnd [

	^ position = record size
]

{ #category : 'differences' }
TacPlayback >> differences [
	"Where an AI would have played otherwise than the record, as turn number -> unit name, in order."

	^ differences asArray
]

{ #category : 'reading' }
TacPlayback >> nextTurnOf: aUnit [
	"The messages of the next turn, which must be one of aUnit."

	| turn |
	self atEnd ifTrue: [ ^ self error: ('The record has no more turns, and {1}''s comes' format: { aUnit name }) ].
	turn := record at: position + 1.
	turn key = aUnit name ifFalse: [
			^ self error: ('The record has a turn of {1} where {2}''s comes' format: {
						   turn key.
						   aUnit name }) ].
	position := position + 1.
	^ turn value
]

{ #category : 'differences' }
TacPlayback >> noteDifferenceOf: aName [
	"The AI of the unit named aName would have played the last turn I gave otherwise."

	differences add: position -> aName
]

{ #category : 'accessing' }
TacPlayback >> position [
	"How many turns I gave so far."

	^ position
]

{ #category : 'initialization' }
TacPlayback >> setRecord: aRecord [

	record := aRecord asArray.
	position := 0.
	differences := OrderedCollection new
]

{ #category : 'accessing' }
TacPlayback >> size [
	"How many turns I hold."

	^ record size
]
