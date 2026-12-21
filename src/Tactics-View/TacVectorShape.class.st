"
I am one shape of a TacVectorArt: an SVG path, its fill and its outline. A fill is a Color, nil for none, or #team or #teamShade, which the picture paints in its team's colours.
"
Class {
	#name : 'TacVectorShape',
	#superclass : 'Object',
	#instVars : [
		'pathString',
		'fill',
		'stroke',
		'strokeWidth',
		'opacity'
	],
	#category : 'Tactics-View',
	#package : 'Tactics-View'
}

{ #category : 'instance creation' }
TacVectorShape class >> path: aString fill: aFill stroke: aColor width: aWidth opacity: anOpacity [

	^ self new
		  setPath: aString
		  fill: aFill
		  stroke: aColor
		  width: aWidth
		  opacity: anOpacity
]

{ #category : 'drawing' }
TacVectorShape >> elementIn: anArt [
	"A new element drawing me, as large as the whole picture: my path is in its coordinates."

	| element |
	element := BlElement new
		           geometry: (BlSvgPath new pathString: pathString);
		           extent: anArt extent;
		           position: anArt origin negated;
		           background: ((anArt paintOf: fill) ifNil: [ Color transparent ]);
		           yourself.
	stroke ifNotNil: [
			element border: (BlBorder builder
					 paint: stroke;
					 width: strokeWidth;
					 joinRound;
					 capRound;
					 build) ].
	opacity < 1 ifTrue: [ element opacity: opacity ].
	^ element
]

{ #category : 'accessing' }
TacVectorShape >> fill [

	^ fill
]

{ #category : 'accessing' }
TacVectorShape >> pathString [

	^ pathString
]

{ #category : 'initialization' }
TacVectorShape >> setPath: aString fill: aFill stroke: aColor width: aWidth opacity: anOpacity [

	pathString := aString.
	fill := aFill.
	stroke := aColor.
	strokeWidth := aWidth.
	opacity := anOpacity
]

{ #category : 'accessing' }
TacVectorShape >> stroke [

	^ stroke
]
