"
I am the row of controls under a fight that can be replayed: First, Back, Run or Pause, Step, Last, then where the fight stands, then the model's own actions and controls. A control that cannot act now is dimmer and does nothing.

I keep no state of the fight: I ask my model, and send it the clicks. My model answers:
- canGoBack, canGoForward, canGoToLast, isRunning: what the controls may do now;
- goToFirst, goBack, run, pause, step, goToLast: what they do;
- replayStatus: a line saying where the fight stands;
- replayActions: more buttons, as name -> block;
- replayControls: more controls, new ones each time, such as a TacDropdown.

The model sends me refresh when any of it changes.

	(TacReplayBar on: aModel) refresh
"
Class {
	#name : 'TacReplayBar',
	#superclass : 'BlElement',
	#instVars : [
		'model',
		'status'
	],
	#category : 'Tactics-View',
	#package : 'Tactics-View'
}

{ #category : 'instance creation' }
TacReplayBar class >> on: aModel [

	^ self new setModel: aModel
]

{ #category : 'private' }
TacReplayBar >> addControl: aString if: aBoolean do: aBlock [
	"A button that runs aBlock, or a dimmer one that does nothing when aBoolean is false."

	self addChild: (aBoolean
			 ifTrue: [ TacButton label: aString do: aBlock ]
			 ifFalse: [ TacButton disabledLabel: aString ])
]

{ #category : 'accessing' }
TacReplayBar >> buttons [

	^ self children copyWithout: status
]

{ #category : 'accessing' }
TacReplayBar >> controlNames [
	"The names of my buttons that act now, in order."

	^ (self buttons select: [ :each | each isEnabled ] thenCollect: [ :each | each label ]) asArray
]

{ #category : 'initialization' }
TacReplayBar >> initialize [
	"My controls wrap onto another line when I am too narrow for them, as in a picture-in-picture panel. A flow layout has no spacing: each control has a margin (see refresh)."

	super initialize.
	self
		layout: BlFlowLayout horizontal;
		padding: (BlInsets all: 3);
		background: (Color r: 0.13 g: 0.13 b: 0.17);
		constraintsDo: [ :c |
				c horizontal matchParent.
				c vertical fitContent ]
]

{ #category : 'accessing' }
TacReplayBar >> model [

	^ model
]

{ #category : 'refreshing' }
TacReplayBar >> refresh [
	"Show the controls as my model allows them now, where the fight stands, and my model's actions and controls."

	self removeChildren.
	self
		addControl: 'First' if: model canGoBack do: [ model goToFirst ];
		addControl: 'Back' if: model canGoBack do: [ model goBack ].
	model isRunning
		ifTrue: [ self addControl: 'Pause' if: true do: [ model pause ] ]
		ifFalse: [ self addControl: 'Run' if: model canGoForward do: [ model run ] ].
	self
		addControl: 'Step' if: model canGoForward do: [ model step ];
		addControl: 'Last' if: model canGoToLast do: [ model goToLast ].
	status := (TacText label: model replayStatus color: Color white)
		          padding: (BlInsets top: 4 bottom: 4);
		          yourself.
	self addChild: status.
	model replayActions do: [ :each | self addChild: (TacButton label: each key do: each value) ].
	self addChildren: model replayControls.
	self children do: [ :each | each margin: (BlInsets all: 3) ]
]

{ #category : 'initialization' }
TacReplayBar >> setModel: aModel [

	model := aModel
]

{ #category : 'accessing' }
TacReplayBar >> statusText [
	"The line saying where the fight stands, as shown."

	^ status text asString
]
