"
I am a one-line text field, as Bloc as loaded has none. A click gives me the keyboard; typed text goes at the end of mine, Backspace takes off the last character, and Return or Escape gives the keyboard back. Each change runs my block with my new text.

	TacTextField text: 'Kara' width: 160 whenChangedDo: [ :aString | ... ]

I take at most maxCharacters characters, and no control characters.
"
Class {
	#name : 'TacTextField',
	#superclass : 'BlElement',
	#instVars : [
		'text',
		'line',
		'isEditing',
		'changeBlock',
		'maxCharacters'
	],
	#category : 'Tactics-View',
	#package : 'Tactics-View'
}

{ #category : 'accessing' }
TacTextField class >> borderColor [

	^ Color r: 0.3 g: 0.3 b: 0.36
]

{ #category : 'accessing' }
TacTextField class >> defaultMaxCharacters [

	^ 24
]

{ #category : 'accessing' }
TacTextField class >> editingBorderColor [

	^ Color r: 0.45 g: 0.6 b: 0.95
]

{ #category : 'accessing' }
TacTextField class >> fieldColor [

	^ Color r: 0.14 g: 0.14 b: 0.18
]

{ #category : 'instance creation' }
TacTextField class >> text: aString width: aWidth whenChangedDo: aBlock [
	"A field aWidth wide showing aString. Each change runs aBlock with the new text."

	^ self new setText: aString width: aWidth do: aBlock
]

{ #category : 'private' }
TacTextField >> beEditing: aBoolean [

	isEditing := aBoolean.
	self showText
]

{ #category : 'editing' }
TacTextField >> erase [
	"Take off my last character."

	text ifEmpty: [ ^ self ].
	text := text allButLast.
	self textChanged
]

{ #category : 'accessing' }
TacTextField >> isEditing [
	"Whether I have the keyboard: I then show a caret after my text."

	^ isEditing
]

{ #category : 'accessing' }
TacTextField >> maxCharacters: anInteger [

	maxCharacters := anInteger
]

{ #category : 'editing' }
TacTextField >> press: aKey [

	aKey = KeyboardKey backspace ifTrue: [ ^ self erase ].
	(aKey = KeyboardKey enter or: [ aKey = KeyboardKey escape ]) ifTrue: [ self loseFocus ]
]

{ #category : 'initialization' }
TacTextField >> setText: aString width: aWidth do: aBlock [

	text := aString.
	maxCharacters := self class defaultMaxCharacters.
	isEditing := false.
	changeBlock := aBlock.
	self
		geometry: (BlRoundedRectangleGeometry cornerRadius: 6);
		background: self class fieldColor;
		padding: (BlInsets
				 top: 4
				 left: 8
				 bottom: 4
				 right: 8);
		layout: BlLinearLayout horizontal;
		constraintsDo: [ :c |
				c horizontal exact: aWidth.
				c vertical fitContent ].
	self showText.
	self addEventHandlerOn: BlClickEvent do: [ :event | self requestFocus ].
	self addEventHandlerOn: BlFocusEvent do: [ :event | self beEditing: true ].
	self addEventHandlerOn: BlBlurEvent do: [ :event | self beEditing: false ].
	self addEventHandlerOn: BlTextInputEvent do: [ :event | self type: event text ].
	self addEventHandlerOn: BlKeyDownEvent do: [ :event | self press: event key ]
]

{ #category : 'private' }
TacTextField >> showText [

	self
		border: (BlBorder
				 paint: (isEditing
						  ifTrue: [ self class editingBorderColor ]
						  ifFalse: [ self class borderColor ])
				 width: 1);
		removeChildren;
		addChild: (TacText
				 label: (isEditing
						  ifTrue: [ text , '|' ]
						  ifFalse: [ text ])
				 color: Color white)
]

{ #category : 'accessing' }
TacTextField >> text [

	^ text
]

{ #category : 'private' }
TacTextField >> textChanged [

	self showText.
	changeBlock value: text
]

{ #category : 'editing' }
TacTextField >> type: aString [
	"Add aString at the end of my text, but for its control characters and what goes past maxCharacters."

	| typed |
	typed := aString select: [ :each | each asInteger >= 32 and: [ each asInteger ~= 127 ] ].
	(typed isEmpty or: [ text size >= maxCharacters ]) ifTrue: [ ^ self ].
	text := text , (typed first: (typed size min: maxCharacters - text size)).
	self textChanged
]
