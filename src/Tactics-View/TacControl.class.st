"
I am what a person clicks: a button, a checkbox, a dropdown. While I can act, I light up under the pointer, and a click runs activate, which my subclasses define. Disabled, I am as dim as my subclass draws me, and neither the pointer nor a click changes anything.

My subclasses also answer label, the text I show.
"
Class {
	#name : 'TacControl',
	#superclass : 'BlElement',
	#instVars : [
		'restColor',
		'isEnabled'
	],
	#category : 'Tactics-View',
	#package : 'Tactics-View'
}

{ #category : 'acting' }
TacControl >> activate [
	"What a click does while I can act."

	self subclassResponsibility
]

{ #category : 'initialization' }
TacControl >> beDisabled [

	isEnabled := false
]

{ #category : 'acting' }
TacControl >> clicked [

	isEnabled ifTrue: [ self activate ]
]

{ #category : 'initialization' }
TacControl >> initialize [
	"A rounded box around what my subclass puts in it. Bloc sends the second of two quick clicks on the same element as a double click only, not as a click: it counts all the same, or a control that stays in place would lose it."

	super initialize.
	isEnabled := true.
	self
		geometry: (BlRoundedRectangleGeometry cornerRadius: 6);
		padding: (BlInsets
				 top: 4
				 left: 10
				 bottom: 4
				 right: 10);
		layout: BlLinearLayout horizontal;
		constraintsDo: [ :c |
				c horizontal fitContent.
				c vertical fitContent ].
	self addEventHandlerOn: BlMouseEnterEvent do: [ :event | self lightUp: true ].
	self addEventHandlerOn: BlMouseLeaveEvent do: [ :event | self lightUp: false ].
	self addEventHandlerOn: BlClickEvent do: [ :event | self clicked ].
	self addEventHandlerOn: BlDoubleClickEvent do: [ :event | self clicked ]
]

{ #category : 'testing' }
TacControl >> isEnabled [
	"Whether a click does something now."

	^ isEnabled
]

{ #category : 'accessing' }
TacControl >> label [
	"The text I show."

	^ self subclassResponsibility
]

{ #category : 'private' }
TacControl >> lightUp: aBoolean [
	"Show whether the pointer is over me, if a click would do something."

	isEnabled ifFalse: [ ^ self ].
	self background: (aBoolean
			 ifTrue: [ self litColor ]
			 ifFalse: [ restColor ])
]

{ #category : 'accessing' }
TacControl >> litColor [
	"My colour under the pointer."

	^ restColor mixed: 0.85 with: Color white
]

{ #category : 'initialization' }
TacControl >> restColor: aColor [
	"My colour while the pointer is elsewhere."

	restColor := aColor.
	self background: aColor
]
