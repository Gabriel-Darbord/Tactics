"
I am a choice among several: I show what is chosen, and a click opens a TacDropdownList of every choice, each with a note on what it is. Choosing another one shows it and runs my block with it. Choosing what is chosen already only closes the list.

	TacDropdown
		choices: #( 1 2 3 )
		chosen: 2
		named: [ :each | each printString ]
		noted: [ :each | 'A number' ]
		whenChosenDo: [ :each | ... ]

I tell my choices apart by their names. What is chosen may be none of them, as when it is gone since: I show its name all the same.

I am as wide as my longest name, so that a choice moves nothing around me; a name longer than maxNameWidth is cut.
"
Class {
	#name : 'TacDropdown',
	#superclass : 'TacControl',
	#instVars : [
		'choices',
		'chosen',
		'nameBlock',
		'noteBlock',
		'changeBlock',
		'nameWidth',
		'list'
	],
	#category : 'Tactics-View',
	#package : 'Tactics-View'
}

{ #category : 'instance creation' }
TacDropdown class >> choices: someObjects chosen: anObject named: aNameBlock noted: aNoteBlock whenChosenDo: aBlock [
	"A dropdown of someObjects that shows anObject. aNameBlock names each, and aNoteBlock says what it is in a line, or answers ''. Choosing another one runs aBlock with it."

	^ self new
		  setChoices: someObjects
		  chosen: anObject
		  named: aNameBlock
		  noted: aNoteBlock
		  do: aBlock
]

{ #category : 'instance creation' }
TacDropdown class >> choices: someObjects chosen: anObject named: aNameBlock whenChosenDo: aBlock [

	^ self
		  choices: someObjects
		  chosen: anObject
		  named: aNameBlock
		  noted: [ :each | '' ]
		  whenChosenDo: aBlock
]

{ #category : 'accessing' }
TacDropdown class >> maxNameWidth [
	"How wide a name may show; a longer one is cut."

	^ 180
]

{ #category : 'acting' }
TacDropdown >> activate [

	self open
]

{ #category : 'accessing' }
TacDropdown >> choices [

	^ choices
]

{ #category : 'acting' }
TacDropdown >> choose: anObject [
	"Close my list and choose anObject, as a click on it in the list does. Choosing what is chosen already changes nothing."

	self close.
	(self isChosen: anObject) ifTrue: [ ^ self ].
	chosen := anObject.
	self showName.
	changeBlock value: anObject
]

{ #category : 'accessing' }
TacDropdown >> chosen [

	^ chosen
]

{ #category : 'acting' }
TacDropdown >> close [
	"Close my list, if it is open."

	list ifNotNil: [ :open |
			list := nil.
			open removeFromParent ]
]

{ #category : 'testing' }
TacDropdown >> isChosen: anObject [

	^ (self nameOf: anObject) = self label
]

{ #category : 'testing' }
TacDropdown >> isOpen [

	^ list isNotNil
]

{ #category : 'accessing' }
TacDropdown >> label [
	"The name of what is chosen, whole."

	^ self nameOf: chosen
]

{ #category : 'accessing' }
TacDropdown >> list [
	"My list while it is open, else nil."

	^ list
]

{ #category : 'accessing' }
TacDropdown >> nameOf: anObject [

	^ nameBlock value: anObject
]

{ #category : 'accessing' }
TacDropdown >> names [
	"The names of my choices, in the order of my list."

	^ choices collect: [ :each | self nameOf: each ] as: Array
]

{ #category : 'building' }
TacDropdown >> newArrow [

	^ BlElement new
		  geometry: BlTriangleGeometry new beBottom;
		  background: (Color r: 0.7 g: 0.72 b: 0.8);
		  extent: 9 @ 6;
		  margin: (BlInsets left: 10);
		  yourself
]

{ #category : 'accessing' }
TacDropdown >> noteOf: anObject [

	^ noteBlock value: anObject
]

{ #category : 'acting' }
TacDropdown >> open [
	"Show my list over the window I am in. Out of a window, there is nowhere to show it."

	self close.
	self space ifNotNil: [ :window |
			list := TacDropdownList of: self.
			list showOver: window root ]
]

{ #category : 'initialization' }
TacDropdown >> setChoices: someObjects chosen: anObject named: aNameBlock noted: aNoteBlock do: aBlock [

	choices := someObjects.
	chosen := anObject.
	nameBlock := aNameBlock.
	noteBlock := aNoteBlock.
	changeBlock := aBlock.
	nameWidth := (self names , { self label } collect: [ :each | TacText widthOf: each ]) max min: self class maxNameWidth.
	self
		restColor: TacTextField fieldColor;
		border: (BlBorder paint: TacTextField borderColor width: 1);
		layout: BlLinearLayout horizontal alignCenterLeft.
	self showName
]

{ #category : 'private' }
TacDropdown >> showName [

	self
		removeChildren;
		addChild: ((TacText label: (TacText cut: self label within: nameWidth) color: Color white) constraintsDo: [ :c |
					 c horizontal exact: nameWidth ]);
		addChild: self newArrow
]
