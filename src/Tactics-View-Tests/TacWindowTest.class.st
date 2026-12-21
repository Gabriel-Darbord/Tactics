"
I test TacWindow and TacPictureInPicture, with headless hosts: no window opens.
"
Class {
	#name : 'TacWindowTest',
	#superclass : 'BlSpaceTestCase',
	#category : 'Tactics-View-Tests',
	#package : 'Tactics-View-Tests'
}

{ #category : 'helpers' }
TacWindowTest >> press: aLabel in: anElement [

	(anElement allChildrenBreadthFirstSelect: [ :each | (each isKindOf: TacButton) and: [ each label = aLabel ] ]) first
		dispatchEvent: BlClickEvent new
]

{ #category : 'helpers' }
TacWindowTest >> screenWithPanel [
	"A screen of 1000 by 600 in my space, its children one under the other, and a panel over it. A pop-out opens no window."

	| screen pip |
	screen := BlElement new
		          layout: BlLinearLayout vertical;
		          extent: 1000 @ 600;
		          addChild: (BlElement new extent: 1000 @ 100);
		          yourself.
	space extent: 1000 @ 600.
	space root addChild: screen.
	space settle.
	pip := TacPictureInPicture titled: 'Replay' showing: (BlElement new background: Color blue).
	pip whenPoppingOutDo: [ :window |
			window
				host: BlHeadlessHost default;
				open ].
	pip showOver: screen.
	space settle.
	^ pip
]

{ #category : 'tests' }
TacWindowTest >> testAPanelFloatsNearTheCornerOfItsParent [
	"Its parent lays its other children one under the other; the panel stays where it is put, its content under the title bar."

	| pip |
	pip := self screenWithPanel.
	self assert: pip parent extent equals: 1000 @ 600.
	self assert: pip position equals: 1000 @ 600 - (560 @ 360) - 24.
	self assert: pip content extent equals: 560 @ (360 - TacPictureInPicture barHeight)
]

{ #category : 'tests' }
TacWindowTest >> testAWindowShowsItsElementInASpaceOfItsOwn [

	| element window |
	element := BlElement new.
	window := TacWindow on: element titled: 'Fight' extent: 300 @ 200.
	window host: BlHeadlessHost default.
	window open.
	window space settle.
	self assert: window isOpen.
	self assert: element parent identicalTo: window space root.
	self assert: element extent equals: 300 @ 200.
	self assert: window title equals: 'Fight'.
	self deny: window space identicalTo: space.
	window close.
	window space settle.
	self deny: window isOpen
]

{ #category : 'tests' }
TacWindowTest >> testCloseRemovesThePanel [

	| pip screen |
	pip := self screenWithPanel.
	screen := pip parent.
	self press: 'Close' in: pip.
	self assert: pip parent isNil.
	self assert: screen childrenCount equals: 1
]

{ #category : 'tests' }
TacWindowTest >> testDraggingTheTitleBarMovesThePanelInsideItsParent [

	| pip bar start |
	pip := self screenWithPanel.
	bar := pip children first.
	start := pip position.
	bar eventSimulator dragBy: -100 @ -50.
	space settle.
	self assert: pip position equals: start - (100 @ 50).
	bar eventSimulator dragBy: 2000 @ 2000.
	space settle.
	self assert: pip position equals: 1000 @ 600 - pip extent
]

{ #category : 'tests' }
TacWindowTest >> testPopOutMovesTheContentIntoAWindow [

	| pip content window |
	pip := self screenWithPanel.
	content := pip content.
	window := pip popOut.
	window space settle.
	self assert: pip parent isNil.
	self assert: content parent identicalTo: window space root.
	self assert: window title equals: 'Replay'.
	self assert: window space extent equals: 560 @ 360.
	self assert: window isOpen.
	window close
]
