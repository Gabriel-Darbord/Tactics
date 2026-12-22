"
I test TacReplayBar on a TacFakeReplay: the controls it shows, and the messages its clicks send.
"
Class {
	#name : 'TacReplayBarTest',
	#superclass : 'TestCase',
	#category : 'Tactics-View-Tests',
	#package : 'Tactics-View-Tests'
}

{ #category : 'running' }
TacReplayBarTest >> barOn: aModel [

	^ (TacReplayBar on: aModel)
		  refresh;
		  yourself
]

{ #category : 'running' }
TacReplayBarTest >> click: aLabel in: aBar [

	(aBar buttons detect: [ :each | each label = aLabel ]) dispatchEvent: BlClickEvent new
]

{ #category : 'tests' }
TacReplayBarTest >> testAtTheStartOnlyTheWayForwardActs [

	| model bar |
	model := TacFakeReplay new.
	bar := self barOn: model.
	self assert: bar controlNames equals: #( 'Run' 'Step' 'Last' 'Play on' 'Grid' ).
	self assert: bar statusText equals: 'Turn 0 of 10'.
	self click: 'Back' in: bar.
	self assertEmpty: model clicks
]

{ #category : 'tests' }
TacReplayBarTest >> testEachControlSendsItsMessage [

	| model bar |
	model := TacFakeReplay new turn: 4 running: false.
	bar := self barOn: model.
	#( 'First' 'Back' 'Run' 'Step' 'Last' 'Play on' 'Grid' ) do: [ :each | self click: each in: bar ].
	self assert: model clicks equals: #( #goToFirst #goBack #run #step #goToLast #playOn #grid )
]

{ #category : 'tests' }
TacReplayBarTest >> testRunningShowsPauseAndTheEndShowsNoWayForward [

	self
		assert: (self barOn: (TacFakeReplay new turn: 4 running: true)) controlNames
		equals: #( 'First' 'Back' 'Pause' 'Step' 'Last' 'Play on' 'Grid' ).
	self assert: (self barOn: (TacFakeReplay new turn: 10 running: false)) controlNames equals: #( 'First' 'Back' 'Play on' 'Grid' )
]
