"
Something that happened in race to ten, as one line of text: a count, which ends the turn, or what an AI said or why it was stopped, which does not.
"
Class {
	#name : 'TacRaceEvent',
	#superclass : 'TacEvent',
	#instVars : [
		'unitName',
		'text',
		'endsTurn'
	],
	#category : 'Tactics-Tests',
	#package : 'Tactics-Tests'
}

{ #category : 'instance creation' }
TacRaceEvent class >> unit: aName text: aString endsTurn: aBoolean [

	^ self new setUnitName: aName text: aString endsTurn: aBoolean
]

{ #category : 'printing' }
TacRaceEvent >> describeOn: aStream [

	aStream
		nextPutAll: unitName;
		nextPutAll: ': ';
		nextPutAll: text
]

{ #category : 'testing' }
TacRaceEvent >> endsTurn [

	^ endsTurn
]

{ #category : 'initialization' }
TacRaceEvent >> setUnitName: aName text: aString endsTurn: aBoolean [

	unitName := aName.
	text := aString.
	endsTurn := aBoolean
]
