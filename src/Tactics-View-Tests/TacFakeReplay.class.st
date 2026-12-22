"
I am the model of a TacReplayBar in its tests: a fight of size turns that stands at turn, running or not. I note each message the bar sends me when clicked.
"
Class {
	#name : 'TacFakeReplay',
	#superclass : 'Object',
	#instVars : [
		'turn',
		'size',
		'isRunning',
		'clicks'
	],
	#category : 'Tactics-View-Tests',
	#package : 'Tactics-View-Tests'
}

{ #category : 'model' }
TacFakeReplay >> canGoBack [

	^ turn > 0
]

{ #category : 'model' }
TacFakeReplay >> canGoForward [

	^ turn < size
]

{ #category : 'model' }
TacFakeReplay >> canGoToLast [

	^ turn < size
]

{ #category : 'accessing' }
TacFakeReplay >> clicks [

	^ clicks asArray
]

{ #category : 'model' }
TacFakeReplay >> goBack [

	clicks add: #goBack
]

{ #category : 'model' }
TacFakeReplay >> goToFirst [

	clicks add: #goToFirst
]

{ #category : 'model' }
TacFakeReplay >> goToLast [

	clicks add: #goToLast
]

{ #category : 'initialization' }
TacFakeReplay >> initialize [

	super initialize.
	turn := 0.
	size := 10.
	isRunning := false.
	clicks := OrderedCollection new
]

{ #category : 'model' }
TacFakeReplay >> isRunning [

	^ isRunning
]

{ #category : 'model' }
TacFakeReplay >> pause [

	clicks add: #pause
]

{ #category : 'model' }
TacFakeReplay >> replayActions [

	^ { ('Play on' -> [ clicks add: #playOn ]) }
]

{ #category : 'model' }
TacFakeReplay >> replayControls [

	^ { (TacCheckbox label: 'Grid' isOn: false whenChangedDo: [ :isOn | clicks add: #grid ]) }
]

{ #category : 'model' }
TacFakeReplay >> replayStatus [

	^ 'Turn {1} of {2}' format: {
			  turn.
			  size }
]

{ #category : 'model' }
TacFakeReplay >> run [

	clicks add: #run
]

{ #category : 'model' }
TacFakeReplay >> step [

	clicks add: #step
]

{ #category : 'initialization' }
TacFakeReplay >> turn: anInteger running: aBoolean [

	turn := anInteger.
	isRunning := aBoolean
]
