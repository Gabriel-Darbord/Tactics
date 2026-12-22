"
The current unit of race to ten adds count, 1, 2 or 3, to the total. It ends the turn.
"
Class {
	#name : 'TacRaceAdd',
	#superclass : 'TacAction',
	#instVars : [
		'unitName',
		'count'
	],
	#category : 'Tactics-Tests',
	#package : 'Tactics-Tests'
}

{ #category : 'instance creation' }
TacRaceAdd class >> fromFields: someFields [

	^ self unit: someFields first count: someFields second
]

{ #category : 'instance creation' }
TacRaceAdd class >> unit: aName count: aCount [

	^ self new setUnitName: aName count: aCount
]

{ #category : 'battle' }
TacRaceAdd >> applyIn: aBattle [

	aBattle add: count by: unitName
]

{ #category : 'battle' }
TacRaceAdd >> checkIn: aBattle [

	aBattle checkAdd: count by: unitName
]

{ #category : 'copying' }
TacRaceAdd >> copyForBattleIfBroken: aBlock [

	count class == SmallInteger ifFalse: [ ^ aBlock value ].
	^ self class unit: (self copyOfName: unitName ifBroken: aBlock) count: count
]

{ #category : 'printing' }
TacRaceAdd >> describeOn: aStream [

	aStream
		nextPutAll: unitName;
		nextPutAll: ' adds ';
		print: count
]

{ #category : 'comparing' }
TacRaceAdd >> fields [

	^ {
		  unitName.
		  count }
]

{ #category : 'initialization' }
TacRaceAdd >> setUnitName: aName count: aCount [

	unitName := aName.
	count := aCount
]
