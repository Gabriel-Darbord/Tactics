"
I show an element that may be longer than I am: the wheel scrolls it, and a bar on my right, which can be dragged, says how much there is and where it stands. The bar hides while all of my content shows.

	TacScrollPane on: aLongElement

My content takes my width, and its own height.
"
Class {
	#name : 'TacScrollPane',
	#superclass : 'BlElement',
	#instVars : [
		'content',
		'scroller',
		'bar'
	],
	#category : 'Tactics-View',
	#package : 'Tactics-View'
}

{ #category : 'instance creation' }
TacScrollPane class >> on: anElement [

	^ self new setContent: anElement
]

{ #category : 'accessing' }
TacScrollPane >> content [

	^ content
]

{ #category : 'initialization' }
TacScrollPane >> initialize [

	super initialize.
	self constraintsDo: [ :c |
			c horizontal matchParent.
			c vertical matchParent ]
]

{ #category : 'testing' }
TacScrollPane >> isLongerThanShown [
	"Whether there is something to scroll to."

	^ content height > scroller height
]

{ #category : 'building' }
TacScrollPane >> newBar [

	| new |
	new := BlVerticalScrollbarElement new.
	new thumb
		geometry: (BlRoundedRectangleGeometry cornerRadius: 4);
		background: (Color white alpha: 0.3).
	new track background: Color transparent.
	^ new
		  constraintsDo: [ :c |
				  c ignoreByLayout.
				  c ignored horizontal alignRight ];
		  attachTo: scroller;
		  yourself
]

{ #category : 'scrolling' }
TacScrollPane >> offset [
	"How much of my content is scrolled past my top."

	^ scroller computeVerticalScrollOffset
]

{ #category : 'scrolling' }
TacScrollPane >> revealFrom: top to: bottom [
	"Scroll as little as needed to show the part of my content between top and bottom."

	top < self offset ifTrue: [ ^ self scrollTo: top ].
	bottom > (self offset + scroller height) ifTrue: [ self scrollTo: bottom - scroller height ]
]

{ #category : 'scrolling' }
TacScrollPane >> scrollTo: aNumber [
	"Have aNumber of my content scrolled past my top, or as much of it as there is."

	scroller scrollBy: 0 @ (aNumber - self offset)
]

{ #category : 'initialization' }
TacScrollPane >> setContent: anElement [

	content := anElement.
	scroller := content asScrollableElement.
	bar := self newBar.
	self
		addChild: scroller;
		addChild: bar.
	{
		content.
		scroller } do: [ :each | each addEventHandlerOn: BlElementExtentChangedEvent do: [ :event | bar updateThumbPosition ] ]
]

{ #category : 'scrolling' }
TacScrollPane >> startAt: aNumber [
	"Scroll to aNumber once I am laid out for the first time."

	self whenLayoutedDoOnce: [ :event | self scrollTo: aNumber ]
]
