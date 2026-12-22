"
I am the open list of a TacDropdown. I cover the whole window, unseen, so that a click anywhere else closes me and does nothing more; my panel holds a row for each choice: a dot by the one chosen, its name and its note. A click on a row chooses it. The arrow keys move the mark, Return chooses the row marked, and Escape closes me.

My panel is under the dropdown, or above it when there is more room there, and scrolls when the room is too short for every row. I close when the window changes size, as the dropdown may have moved.
"
Class {
	#name : 'TacDropdownList',
	#superclass : 'BlElement',
	#instVars : [
		'dropdown',
		'panel',
		'pane',
		'rows',
		'marked',
		'roomExtent'
	],
	#category : 'Tactics-View',
	#package : 'Tactics-View'
}

{ #category : 'accessing' }
TacDropdownList class >> margin [
	"How far the panel stays from the edges of the window."

	^ 8
]

{ #category : 'accessing' }
TacDropdownList class >> markColor [

	^ Color r: 0.27 g: 0.32 b: 0.5
]

{ #category : 'accessing' }
TacDropdownList class >> maxWidth [
	"How wide the panel may be: a note is cut to fit."

	^ 760
]

{ #category : 'instance creation' }
TacDropdownList class >> of: aDropdown [

	^ self new setDropdown: aDropdown
]

{ #category : 'accessing' }
TacDropdownList class >> padding [
	"Around the rows, inside the panel."

	^ 5
]

{ #category : 'accessing' }
TacDropdownList class >> rowHeight [

	^ 26
]

{ #category : 'accessing' }
TacDropdownList class >> widthAroundTexts [
	"What the panel needs besides its names and notes: the dot, the gap before a name and the one before a note, the padding of a row and of the panel, and the scroll bar."

	^ 8 + 10 + 16 + (2 * 8) + (2 * self padding) + 10
]

{ #category : 'choosing' }
TacDropdownList >> chooseMarked [

	dropdown choose: (dropdown choices at: marked)
]

{ #category : 'choosing' }
TacDropdownList >> close [

	dropdown close
]

{ #category : 'initialization' }
TacDropdownList >> initialize [

	super initialize.
	self constraintsDo: [ :c |
			c horizontal matchParent.
			c vertical matchParent ].
	self addEventHandlerOn: BlClickEvent do: [ :event | self close ].
	self addEventHandlerOn: BlKeyDownEvent do: [ :event | self press: event key ].
	self addEventHandlerOn: BlElementExtentChangedEvent do: [ :event | self extent = roomExtent ifFalse: [ self close ] ]
]

{ #category : 'choosing' }
TacDropdownList >> mark: anIndex [
	"Mark the row at anIndex: Return chooses it."

	(rows at: marked) background: Color transparent.
	marked := anIndex.
	(rows at: marked) background: self class markColor
]

{ #category : 'accessing' }
TacDropdownList >> marked [
	"The index of the row marked."

	^ marked
]

{ #category : 'building' }
TacDropdownList >> newDot [
	"What shows the choice made, among the rows."

	^ BlElement new
		  geometry: BlEllipseGeometry new;
		  background: TacTextField editingBorderColor;
		  extent: 8 @ 8;
		  yourself
]

{ #category : 'building' }
TacDropdownList >> newPanel [
	"The rows, one under the other, in a box that scrolls."

	pane := TacScrollPane on: (BlElement new
			         layout: BlLinearLayout vertical;
			         constraintsDo: [ :c |
					         c horizontal matchParent.
					         c vertical fitContent ];
			         addChildren: rows;
			         yourself).
	^ BlElement new
		  layout: BlLinearLayout vertical;
		  geometry: (BlRoundedRectangleGeometry cornerRadius: 6);
		  padding: (BlInsets all: self class padding);
		  background: (Color r: 0.16 g: 0.16 b: 0.21);
		  border: (BlBorder paint: (Color r: 0.4 g: 0.4 b: 0.5) width: 1);
		  addChild: pane;
		  yourself
]

{ #category : 'building' }
TacDropdownList >> newRowOf: anObject at: anIndex nameWidth: aNameWidth noteWidth: aNoteWidth [

	^ BlElement new
		  layout: BlLinearLayout horizontal alignCenterLeft;
		  geometry: (BlRoundedRectangleGeometry cornerRadius: 4);
		  padding: (BlInsets left: 8 right: 8);
		  constraintsDo: [ :c |
				  c horizontal matchParent.
				  c vertical exact: self class rowHeight ];
		  addChildren: {
				  ((dropdown isChosen: anObject)
					   ifTrue: [ self newDot ]
					   ifFalse: [ BlElement new extent: 8 @ 8 ]).
				  ((TacText label: (dropdown nameOf: anObject) color: Color white)
					   margin: (BlInsets left: 10);
					   constraintsDo: [ :c | c horizontal exact: aNameWidth ]).
				  ((TacText label: (TacText cut: (dropdown noteOf: anObject) within: aNoteWidth) color: (Color r: 0.6 g: 0.63 b: 0.7))
					   margin: (BlInsets left: 16);
					   yourself) };
		  addEventHandlerOn: BlMouseEnterEvent do: [ :event | self mark: anIndex ];
		  addEventHandlerOn: BlClickEvent do: [ :event | dropdown choose: anObject ];
		  yourself
]

{ #category : 'accessing' }
TacDropdownList >> panel [

	^ panel
]

{ #category : 'showing' }
TacDropdownList >> placePanel: aPoint [
	"Give the panel aPoint as extent, under the dropdown, or above it when the rows do not fit under and there is more room above, no higher than the room there. It stays inside the window."

	| margin anchor below above height top |
	margin := self class margin.
	anchor := dropdown boundsInSpace.
	below := roomExtent y - anchor bottom - margin - 4.
	above := anchor top - margin - 4.
	(aPoint y <= below or: [ below >= above ])
		ifTrue: [
				height := aPoint y min: below.
				top := anchor bottom + 4 ]
		ifFalse: [
				height := aPoint y min: above.
				top := anchor top - 4 - height ].
	panel
		extent: aPoint x @ height;
		position: ((anchor left min: roomExtent x - aPoint x - margin) max: margin) @ top
]

{ #category : 'choosing' }
TacDropdownList >> press: aKey [

	aKey = KeyboardKey escape ifTrue: [ ^ self close ].
	(aKey = KeyboardKey enter or: [ aKey = KeyboardKey keypadEnter ]) ifTrue: [ ^ self chooseMarked ].
	aKey = KeyboardKey up ifTrue: [ ^ self reveal: (marked - 1 max: 1) ].
	aKey = KeyboardKey down ifTrue: [ self reveal: (marked + 1 min: rows size) ]
]

{ #category : 'choosing' }
TacDropdownList >> reveal: anIndex [
	"Mark the row at anIndex, and scroll to it if it is out of sight."

	self mark: anIndex.
	pane revealFrom: anIndex - 1 * self class rowHeight to: anIndex * self class rowHeight
]

{ #category : 'accessing' }
TacDropdownList >> rows [

	^ rows
]

{ #category : 'initialization' }
TacDropdownList >> setDropdown: aDropdown [

	dropdown := aDropdown
]

{ #category : 'showing' }
TacDropdownList >> showOver: aRoot [
	"Cover aRoot, the root of the dropdown's window, with my panel by the dropdown, the choice made marked and in sight, and take the keyboard."

	| names nameWidth noteWidth around |
	roomExtent := aRoot extent.
	names := dropdown names.
	around := self class widthAroundTexts.
	nameWidth := (names collect: [ :each | TacText widthOf: each ]) max.
	noteWidth := (dropdown choices collect: [ :each | TacText widthOf: (dropdown noteOf: each) ] as: Array) max.
	noteWidth := noteWidth min: ((self class maxWidth min: roomExtent x - (2 * self class margin)) - nameWidth - around max: 0).
	marked := (names indexOf: dropdown label) max: 1.
	rows := (dropdown choices withIndexCollect: [ :each :index |
			         self
				         newRowOf: each
				         at: index
				         nameWidth: nameWidth
				         noteWidth: noteWidth ]) asArray.
	panel := self newPanel.
	self placePanel: nameWidth + noteWidth + around @ (rows size * self class rowHeight + (2 * self class padding)).
	self addChild: panel.
	aRoot addChild: self.
	self mark: marked.
	pane whenLayoutedDoOnce: [ :event | self reveal: marked ].
	self requestFocus
]
