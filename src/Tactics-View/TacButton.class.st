"
I am a button: a rounded label that runs a block when clicked. A selected button is lighter. Use me for every button, so that all look alike; for a choice, see TacDropdown and TacCheckbox.

	TacButton label: 'End turn' do: [ ... ]
"
Class {
	#name : 'TacButton',
	#superclass : 'TacControl',
	#instVars : [
		'label',
		'isSelected',
		'action'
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

{ #category : 'acting' }
TacButton >> activate [

	action value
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
	action := aBlock.
	self
		restColor: aColor;
		addChild: (TacText label: aString color: aTextColor)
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
