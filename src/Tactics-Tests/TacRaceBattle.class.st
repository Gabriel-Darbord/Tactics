"
I am a tiny game, to show that TacBattle serves any game: race to ten. Two units take turns adding 1, 2 or 3 to a shared total (TacRaceAdd); the one who reaches 10 wins. I have no board.

	(TacRaceBattle between: 'Ann' and: 'Bob') apply: (TacRaceAdd unit: 'Ann' count: 2)
"
Class {
	#name : 'TacRaceBattle',
	#superclass : 'TacBattle',
	#instVars : [
		'units',
		'turnIndex',
		'total',
		'winner'
	],
	#category : 'Tactics-Tests',
	#package : 'Tactics-Tests'
}

{ #category : 'instance creation' }
TacRaceBattle class >> between: aName and: anotherName [

	^ self new setUnits: {
			  (TacRaceUnit named: aName).
			  (TacRaceUnit named: anotherName) }
]

{ #category : 'AI hooks' }
TacRaceBattle >> actionClassesForAIs [

	^ { TacRaceAdd }
]

{ #category : 'applying' }
TacRaceBattle >> add: aCount by: aName [

	total := total + aCount.
	self record: (TacRaceEvent
			 unit: aName
			 text: ('adds {1}, total {2}' format: {
						  aCount.
						  total })
			 endsTurn: true).
	total >= 10
		ifTrue: [ winner := aName ]
		ifFalse: [ turnIndex := 3 - turnIndex ]
]

{ #category : 'checking' }
TacRaceBattle >> checkAdd: aCount by: aName [

	self isOver ifTrue: [ self refuse: 'the race is over' ].
	aName = self currentUnit name ifFalse: [ self refuse: 'it is not the turn of ' , aName ].
	(aCount isInteger and: [ aCount between: 1 and: 3 ]) ifFalse: [ self refuse: 'a turn adds 1, 2 or 3' ]
]

{ #category : 'accessing' }
TacRaceBattle >> currentUnit [

	^ units at: turnIndex
]

{ #category : 'AI hooks' }
TacRaceBattle >> endTurnOf: aName [
	"A turn must add: one that ends otherwise adds 1."

	^ TacRaceAdd unit: aName count: 1
]

{ #category : 'testing' }
TacRaceBattle >> isOver [

	^ winner isNotNil
]

{ #category : 'private' }
TacRaceBattle >> lockedObjects [

	^ super lockedObjects
		  add: units;
		  addAll: units;
		  yourself
]

{ #category : 'copying' }
TacRaceBattle >> postCopy [

	super postCopy.
	self lock
]

{ #category : 'AI hooks' }
TacRaceBattle >> remarkOf: aName text: aString [

	^ TacRaceEvent unit: aName text: aString endsTurn: false
]

{ #category : 'initialization' }
TacRaceBattle >> setUnits: someUnits [

	units := someUnits.
	turnIndex := 1.
	total := 0.
	self setUpLogAndControllersOf: (units collect: [ :each | each name ]).
	self lock
]

{ #category : 'AI hooks' }
TacRaceBattle >> stopOf: aName reason: aString [

	^ TacRaceEvent unit: aName text: 'stopped: ' , aString endsTurn: false
]

{ #category : 'accessing' }
TacRaceBattle >> total [

	^ total
]

{ #category : 'AI hooks' }
TacRaceBattle >> turnFor: aName link: aRunner [

	^ TacRaceTurn unit: aName battle: self copy link: aRunner
]

{ #category : 'accessing' }
TacRaceBattle >> winner [
	"The name of the unit who reached 10, or nil."

	^ winner
]
