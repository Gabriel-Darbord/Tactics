"
I check what the controls share, and TacButton and TacCheckbox, in a space.
"
Class {
	#name : 'TacControlTest',
	#superclass : 'BlSpaceTestCase',
	#category : 'Tactics-View-Tests',
	#package : 'Tactics-View-Tests'
}

{ #category : 'helpers' }
TacControlTest >> show: aControl [

	space root addChild: aControl.
	space settle.
	^ aControl
]

{ #category : 'tests' }
TacControlTest >> testAButtonRunsItsBlockAndLightsUpUnderThePointer [

	| clicks button rest |
	clicks := 0.
	button := self show: (TacButton label: 'Go' do: [ clicks := clicks + 1 ]).
	rest := button background.
	button eventSimulator mouseMoveInside.
	self deny: button background equals: rest.
	button eventSimulator click.
	self assert: clicks equals: 1.
	button eventSimulator mouseMoveOutside.
	self assert: button background equals: rest
]

{ #category : 'tests' }
TacControlTest >> testACheckboxSwitchesAtEachClickAndSaysSo [

	| changes checkbox |
	changes := OrderedCollection new.
	checkbox := self show: (TacCheckbox label: 'Fog' isOn: false whenChangedDo: [ :isOn | changes add: isOn ]).
	self deny: checkbox isOn.
	self assertEmpty: checkbox children first children.
	checkbox eventSimulator click.
	self assert: checkbox isOn.
	self assert: checkbox children first children size equals: 1.
	checkbox eventSimulator click.
	self deny: checkbox isOn.
	self assert: changes asArray equals: #( true false )
]

{ #category : 'tests' }
TacControlTest >> testADisabledButtonDoesNotLightUp [

	| button rest |
	button := self show: (TacButton disabledLabel: 'Go').
	rest := button background.
	button eventSimulator mouseMoveInside.
	self assert: button background equals: rest.
	self deny: button isEnabled
]

{ #category : 'tests' }
TacControlTest >> testATextIsCutToFit [

	self assert: (TacText cut: 'Short' within: 200) equals: 'Short'.
	self assert: ((TacText cut: 'A line that is much too long' within: 80) endsWith: '...').
	self assert: (TacText widthOf: (TacText cut: 'A line that is much too long' within: 80)) <= 80
]

{ #category : 'tests' }
TacControlTest >> testAToolOpensInPharosWindow [
	"The block waits for the process that draws Pharo's window, whose next step the test does itself in case it runs in that process. A headless image has no such window to bring forward: that does nothing."

	| opened |
	opened := Semaphore new.
	TacPharoWindow open: [ opened signal ].
	self currentWorld runStepMethods.
	self deny: (opened waitTimeoutMilliseconds: 5000)
]

{ #category : 'tests' }
TacControlTest >> testQuickClicksAllCount [
	"Bloc sends the second of two quick clicks as a double click, not as a click."

	| clicks button |
	clicks := 0.
	button := self show: (TacButton label: '+' do: [ clicks := clicks + 1 ]).
	5 timesRepeat: [ button eventSimulator click ].
	self assert: clicks equals: 5
]
