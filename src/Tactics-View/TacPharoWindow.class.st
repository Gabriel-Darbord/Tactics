"
I stand for the window of Pharo itself, where its tools open: the browser, the debugger. A game has windows of its own, which cover it: a tool opened from a game goes unseen unless I bring this window forward.

	TacPharoWindow open: [ SomeClass browse ]
"
Class {
	#name : 'TacPharoWindow',
	#superclass : 'Object',
	#category : 'Tactics-View',
	#package : 'Tactics-View'
}

{ #category : 'opening' }
TacPharoWindow class >> open: aBlock [
	"Run aBlock, which opens a tool, in the process of Pharo's window, then bring that window before the others."

	self currentWorld defer: [
			aBlock value.
			self toFront ]
]

{ #category : 'private' }
TacPharoWindow class >> osWindow [
	"Pharo's window, or nil when it has none: a headless image draws its world nowhere."

	| renderer |
	renderer := self currentWorld worldState worldRenderer.
	^ (renderer isKindOf: OSWorldRenderer) ifTrue: [ renderer osWindow ]
]

{ #category : 'opening' }
TacPharoWindow class >> toFront [
	"Bring Pharo's window before the others, out of the dock if it is there. An image without one does nothing."

	self osWindow ifNotNil: [ :window |
			window minimized ifTrue: [ window restore ].
			window focus ]
]
