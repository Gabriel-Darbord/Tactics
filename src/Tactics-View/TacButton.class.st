"
I am a button: a rounded label that runs a block when clicked. A selected button is lighter. Use me for every button, so that all look alike.

	TacButton label: 'End turn' do: [ ... ]
"
Class {
	#name : 'TacButton',
	#superclass : 'BlElement',
	#instVars : [
		'label',
		'isSelected',
		'isEnabled'
	],
	#category : 'Tactics-View',
	#package : 'Tactics-View'
}

{ #category : 'instance creation' }
TacButton class >> disabledLabel: aString [
	"A button that cannot act now: dimmer still than a quiet one, and a click does nothing."

	^ self new
		  setLabel: aString
		  color: (Color r: 0.42 g: 0.44 b: 0.5)
		  background: (Color r: 0.17 g: 0.17 b: 0.21)
		  do: [ ];
		  beDisabled;
		  yourself
]

{ #category : 'instance creation' }
TacButton class >> label: aString do: aBlock [

	^ self label: aString selected: false do: aBlock
]

{ #category : 'instance creation' }
TacButton class >> label: aString selected: aBoolean do: aBlock [

	^ self new setLabel: aString selected: aBoolean do: aBlock
]

{ #category : 'instance creation' }
TacButton class >> quietLabel: aString do: aBlock [
	"A button that stands back from those around it: dimmer, for a minor action."

	^ self new
		  setLabel: aString
		  color: (Color r: 0.6 g: 0.63 b: 0.7)
		  background: (Color r: 0.17 g: 0.17 b: 0.21)
		  do: aBlock
]

{ #category : 'initialization' }
TacButton >> beDisabled [

	isEnabled := false
]

{ #category : 'testing' }
TacButton >> isEnabled [
	"Whether a click does something now."

	^ isEnabled
]

{ #category : 'testing' }
TacButton >> isSelected [
	"Whether I show what is chosen now."

	^ isSelected
]

{ #category : 'accessing' }
TacButton >> label [

	^ label
]

{ #category : 'initialization' }
TacButton >> setLabel: aString color: aTextColor background: aColor do: aBlock [

	label := aString.
	isSelected := false.
	isEnabled := true.
	self
		geometry: (BlRoundedRectangleGeometry cornerRadius: 6);
		background: aColor;
		padding: (BlInsets
				 top: 4
				 left: 10
				 bottom: 4
				 right: 10);
		layout: BlLinearLayout horizontal;
		constraintsDo: [ :c |
				c horizontal fitContent.
				c vertical fitContent ];
		addChild: (TacText label: aString color: aTextColor).
	self addEventHandlerOn: BlClickEvent do: [ :event | aBlock value ]
]

{ #category : 'initialization' }
TacButton >> setLabel: aString selected: aBoolean do: aBlock [

	self
		setLabel: aString
		color: Color white
		background: (aBoolean
				 ifTrue: [ Color r: 0.35 g: 0.45 b: 0.75 ]
				 ifFalse: [ Color r: 0.25 g: 0.25 b: 0.3 ])
		do: aBlock.
	isSelected := aBoolean
]
