"
I show an element in a window of its own: a Bloc space, which its host shows as a window of the operating system. Give me a headless host to open no window, as tests do.

	(TacWindow on: anElement titled: 'Replay' extent: 800 @ 500) open
"
Class {
	#name : 'TacWindow',
	#superclass : 'Object',
	#instVars : [
		'space',
		'element'
	],
	#category : 'Tactics-View',
	#package : 'Tactics-View'
}

{ #category : 'instance creation' }
TacWindow class >> on: anElement titled: aString extent: aPoint [
	"A window, not open yet, that shows anElement filling it."

	^ self new setElement: anElement title: aString extent: aPoint
]

{ #category : 'opening' }
TacWindow >> close [

	space close
]

{ #category : 'accessing' }
TacWindow >> element [

	^ element
]

{ #category : 'accessing' }
TacWindow >> host: aBlHost [
	"Show me through aBlHost, before I open: a headless host opens no window."

	space host: aBlHost
]

{ #category : 'testing' }
TacWindow >> isOpen [

	^ space isOpened
]

{ #category : 'opening' }
TacWindow >> open [

	space show
]

{ #category : 'initialization' }
TacWindow >> setElement: anElement title: aString extent: aPoint [

	element := anElement.
	space := BlSpace new
		         title: aString;
		         extent: aPoint;
		         yourself.
	element constraintsDo: [ :c |
			c horizontal matchParent.
			c vertical matchParent ].
	space root addChild: element
]

{ #category : 'accessing' }
TacWindow >> space [

	^ space
]

{ #category : 'accessing' }
TacWindow >> title [

	^ space title
]
