"
I check TacScrollPane in a space of 200 by 100.
"
Class {
	#name : 'TacScrollPaneTest',
	#superclass : 'BlSpaceTestCase',
	#instVars : [
		'pane'
	],
	#category : 'Tactics-View-Tests',
	#package : 'Tactics-View-Tests'
}

{ #category : 'helpers' }
TacScrollPaneTest >> bar [

	^ pane children second
]

{ #category : 'helpers' }
TacScrollPaneTest >> showContentOf: aHeight startingAt: anOffset [

	space extent: 200 @ 100.
	pane := TacScrollPane on: (BlElement new
			         constraintsDo: [ :c |
					         c horizontal matchParent.
					         c vertical exact: aHeight ];
			         yourself).
	pane startAt: anOffset.
	space root addChild: pane.
	space settle
]

{ #category : 'tests' }
TacScrollPaneTest >> testItRevealsAPartWithTheLeastScrolling [

	self showContentOf: 400 startingAt: 0.
	pane revealFrom: 20 to: 50.
	self assert: pane offset equals: 0.
	pane revealFrom: 150 to: 180.
	self assert: pane offset equals: 80.
	pane revealFrom: 40 to: 70.
	self assert: pane offset equals: 40
]

{ #category : 'tests' }
TacScrollPaneTest >> testItScrollsNoFurtherThanItsContent [

	self showContentOf: 400 startingAt: 0.
	pane scrollTo: 120.
	self assert: pane offset equals: 120.
	pane scrollTo: 5000.
	self assert: pane offset equals: 300.
	pane scrollTo: -10.
	self assert: pane offset equals: 0
]

{ #category : 'tests' }
TacScrollPaneTest >> testItStartsWhereAsked [

	self showContentOf: 400 startingAt: 150.
	self assert: pane offset equals: 150
]

{ #category : 'tests' }
TacScrollPaneTest >> testTheBarShowsOnlyWhenThereIsMoreThanFits [

	self showContentOf: 80 startingAt: 0.
	self deny: pane isLongerThanShown.
	self deny: self bar isVisible.
	space root removeChildren.
	self showContentOf: 400 startingAt: 0.
	self assert: pane isLongerThanShown.
	self assert: self bar isVisible.
	self assert: self bar thumb height closeTo: 25 precision: 1
]
