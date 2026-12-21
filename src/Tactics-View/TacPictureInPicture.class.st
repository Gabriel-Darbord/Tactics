"
I am a small panel that floats over an element of a window, and shows another element: a title bar with Pop out and Close, and my content under it. Dragging the title bar moves me, inside my parent. Pop out moves my content into a TacWindow of its own and closes me.

	pip := TacPictureInPicture titled: 'Replay' showing: aBattleView.
	pip showOver: aScreen
"
Class {
	#name : 'TacPictureInPicture',
	#superclass : 'BlElement',
	#instVars : [
		'title',
		'content',
		'opening'
	],
	#category : 'Tactics-View',
	#package : 'Tactics-View'
}

{ #category : 'accessing' }
TacPictureInPicture class >> barHeight [

	^ 30
]

{ #category : 'accessing' }
TacPictureInPicture class >> margin [
	"How far from the corner of its parent a panel first shows."

	^ 24
]

{ #category : 'instance creation' }
TacPictureInPicture class >> titled: aString showing: anElement [

	^ self new setTitle: aString content: anElement
]

{ #category : 'showing' }
TacPictureInPicture >> close [

	self removeFromParent
]

{ #category : 'accessing' }
TacPictureInPicture >> content [

	^ content
]

{ #category : 'initialization' }
TacPictureInPicture >> initialize [

	super initialize.
	opening := [ :window | window open ].
	self
		layout: BlLinearLayout vertical;
		constraintsDo: [ :c | c ignoreByLayout ];
		extent: 560 @ 360;
		geometry: (BlRoundedRectangleGeometry cornerRadius: 8);
		background: (Color r: 0.1 g: 0.1 b: 0.13);
		border: (BlBorder paint: (Color white alpha: 0.5) width: 1);
		clipChildren: true
]

{ #category : 'building' }
TacPictureInPicture >> newBar [
	"The title bar: the title, then Pop out and Close. Dragging it drags me, inside my parent."

	^ BlElement new
		  layout: (BlLinearLayout horizontal cellSpacing: 8);
		  padding: (BlInsets
				   top: 4
				   left: 10
				   bottom: 4
				   right: 6);
		  constraintsDo: [ :c |
				  c horizontal matchParent.
				  c vertical exact: self class barHeight ];
		  background: (Color r: 0.16 g: 0.16 b: 0.2);
		  addChildren: {
				  ((TacText label: title color: Color white)
					   constraintsDo: [ :c | c horizontal matchParent ];
					   yourself).
				  (TacButton quietLabel: 'Pop out' do: [ self popOut ]).
				  (TacButton quietLabel: 'Close' do: [ self close ]) };
		  addEventHandler: (BlPullHandler new
				   target: self;
				   disallowOutOfBounds;
				   yourself);
		  yourself
]

{ #category : 'accessing' }
TacPictureInPicture >> panelExtent [
	"My extent as set, before any layout gives it."

	^ self constraints horizontal resizer size @ self constraints vertical resizer size
]

{ #category : 'showing' }
TacPictureInPicture >> popOut [
	"Move my content into a window of its own, as large as I am, and close. Answer the window."

	| window |
	self close.
	content removeFromParent.
	window := TacWindow on: content titled: title extent: self panelExtent.
	opening value: window.
	^ window
]

{ #category : 'initialization' }
TacPictureInPicture >> setTitle: aString content: anElement [

	title := aString.
	content := anElement.
	content constraintsDo: [ :c |
			c horizontal matchParent.
			c vertical matchParent ].
	self addChildren: {
			self newBar.
			content }
]

{ #category : 'showing' }
TacPictureInPicture >> showOver: anElement [
	"Float over anElement, near its bottom right corner when it has a size already, else near its top left."

	| corner |
	anElement addChild: self.
	corner := anElement extent - self panelExtent - self class margin.
	self position: (corner max: self class margin asPoint)
]

{ #category : 'accessing' }
TacPictureInPicture >> title [

	^ title
]

{ #category : 'accessing' }
TacPictureInPicture >> whenPoppingOutDo: aBlock [
	"Open the window of a pop-out with aBlock, which takes the window: by default it opens it. Tests give it a headless host first."

	opening := aBlock
]
