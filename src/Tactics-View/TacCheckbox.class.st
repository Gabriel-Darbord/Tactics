"
I am a choice between on and off: a small box, ticked when I am on, and a label. A click on either switches me, and runs my block with whether I am on now.

	TacCheckbox label: 'Fog' isOn: false whenChangedDo: [ :isOn | ... ]
"
Class {
	#name : 'TacCheckbox',
	#superclass : 'TacControl',
	#instVars : [
		'label',
		'isOn',
		'changeBlock',
		'box'
	],
	#category : 'Tactics-View',
	#package : 'Tactics-View'
}

{ #category : 'instance creation' }
TacCheckbox class >> label: aString isOn: aBoolean whenChangedDo: aBlock [
	"Each click runs aBlock with whether the box is on now."

	^ self new setLabel: aString isOn: aBoolean do: aBlock
]

{ #category : 'acting' }
TacCheckbox >> activate [

	isOn := isOn not.
	self showBox.
	changeBlock value: isOn
]

{ #category : 'testing' }
TacCheckbox >> isOn [

	^ isOn
]

{ #category : 'accessing' }
TacCheckbox >> label [

	^ label
]

{ #category : 'accessing' }
TacCheckbox >> litColor [

	^ Color white alpha: 0.12
]

{ #category : 'building' }
TacCheckbox >> newTick [

	^ BlElement new
		  geometry: (BlPolylineGeometry vertices: {
						   (3 @ 7).
						   (6 @ 10).
						   (11 @ 4) });
		  border: (BlBorder paint: Color white width: 2);
		  extent: 14 @ 14;
		  yourself
]

{ #category : 'initialization' }
TacCheckbox >> setLabel: aString isOn: aBoolean do: aBlock [

	label := aString.
	isOn := aBoolean.
	changeBlock := aBlock.
	box := BlElement new
		       geometry: (BlRoundedRectangleGeometry cornerRadius: 3);
		       extent: 14 @ 14;
		       yourself.
	self
		restColor: Color transparent;
		layout: BlLinearLayout horizontal alignCenterLeft;
		addChild: box;
		addChild: ((TacText label: aString color: Color white)
				 margin: (BlInsets left: 8);
				 yourself).
	self showBox
]

{ #category : 'private' }
TacCheckbox >> showBox [

	box
		removeChildren;
		background: (isOn
				 ifTrue: [ Color r: 0.35 g: 0.45 b: 0.75 ]
				 ifFalse: [ TacTextField fieldColor ]);
		border: (BlBorder
				 paint: (isOn
						  ifTrue: [ TacTextField editingBorderColor ]
						  ifFalse: [ Color r: 0.5 g: 0.5 b: 0.58 ])
				 width: 1).
	isOn ifTrue: [ box addChild: self newTick ]
]
