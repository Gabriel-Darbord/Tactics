"
I am a picture read from a small part of SVG, drawn with Bloc. Each shape becomes an element whose geometry is a BlSvgPath, so the picture stays sharp at any scale.

The part of SVG I read: a root svg with a viewBox, then path, circle, ellipse, rect and polygon elements, back to front, with the attributes d, cx, cy, r, rx, ry, x, y, width, height, points, fill, stroke, stroke-width, opacity and class. Colours are #rrggbb or none. A style element is skipped. Anything else is an error: a picture outside this part fails when read instead of drawing wrong.

A shape whose class is team takes the team colour I am given (withTeam:), and one whose class is team-shade its darker shade.

I answer width, height and asElement, a new element each time, so I serve as the sprite of an IsoEntity.

	(TacVectorArt fromSvg: aString) withTeam: Color red; asElement
"
Class {
	#name : 'TacVectorArt',
	#superclass : 'Object',
	#instVars : [
		'viewBox',
		'shapes',
		'teamColor',
		'teamShade'
	],
	#category : 'Tactics-View',
	#package : 'Tactics-View'
}

{ #category : 'reading' }
TacVectorArt class >> defaultTeamColor [
	"The team colour of a picture given none."

	^ Color fromHexString: '3b78d8'
]

{ #category : 'instance creation' }
TacVectorArt class >> fromSvg: aString [

	^ self new readSvg: aString
]

{ #category : 'reading' }
TacVectorArt class >> shapeAttributes [

	^ #( 'd' 'cx' 'cy' 'r' 'rx' 'ry' 'x' 'y' 'width' 'height' 'points' 'fill' 'stroke' 'stroke-width' 'opacity' 'class' )
]

{ #category : 'reading' }
TacVectorArt class >> shapeNames [

	^ #( 'path' 'circle' 'ellipse' 'rect' 'polygon' )
]

{ #category : 'drawing' }
TacVectorArt >> asElement [
	"A new element drawing me, as large as my viewBox."

	^ BlElement new
		  extent: self extent;
		  clipChildren: false;
		  addChildren: (shapes collect: [ :each | each elementIn: self ]);
		  yourself
]

{ #category : 'drawing' }
TacVectorArt >> asElementOfHeight: aHeight [
	"A new element drawing me aHeight pixels high, in proportion."

	| scale |
	scale := aHeight / self height.
	^ BlElement new
		  extent: self extent * scale;
		  clipChildren: false;
		  addChild: (self asElement transformDo: [ :t |
						   t
							   topLeftOrigin;
							   scaleBy: scale ]);
		  yourself
]

{ #category : 'drawing' }
TacVectorArt >> asFormOfHeight: aHeight [
	"A form of me, aHeight pixels high, in proportion."

	^ (self asElementOfHeight: aHeight) aeAsForm
]

{ #category : 'reading' }
TacVectorArt >> attributesOf: aTag [
	"The attributes of aTag, by name. Their values are in double quotes."

	| attributes |
	attributes := Dictionary new.
	(aTag allRegexMatches: '[a-zA-Z:-]+="[^"]*"') do: [ :each |
		attributes at: (each copyUpTo: $=) put: (each copyAfter: $") allButLast ].
	^ attributes
]

{ #category : 'reading' }
TacVectorArt >> colorOf: aString [
	"A colour #rrggbb, or nil for none."

	aString = 'none' ifTrue: [ ^ nil ].
	(aString size = 7 and: [
		 aString first = $# and: [ aString allButFirst allSatisfy: [ :each | '0123456789abcdefABCDEF' includes: each ] ] ]) ifFalse: [
		^ self error: 'A colour is #rrggbb or none, not ' , aString ].
	^ Color fromHexString: aString allButFirst
]

{ #category : 'reading' }
TacVectorArt >> ellipseAt: aCentre radii: aPoint [
	"Two half arcs, from the left end to the right end and back."

	^ String streamContents: [ :stream |
			  | arc |
			  arc := [ :x |
				         stream
					         nextPutAll: ' A ';
					         print: aPoint x;
					         space;
					         print: aPoint y;
					         nextPutAll: ' 0 1 0 ';
					         print: x;
					         space;
					         print: aCentre y ].
			  stream
				  nextPutAll: 'M ';
				  print: aCentre x - aPoint x;
				  space;
				  print: aCentre y.
			  arc value: aCentre x + aPoint x.
			  arc value: aCentre x - aPoint x.
			  stream nextPutAll: ' Z' ]
]

{ #category : 'accessing' }
TacVectorArt >> extent [

	^ viewBox extent
]

{ #category : 'reading' }
TacVectorArt >> fillOf: attributes [

	| kind |
	kind := attributes at: 'class' ifAbsent: [ ^ self colorOf: (attributes at: 'fill' ifAbsent: [ '#000000' ]) ].
	kind = 'team' ifTrue: [ ^ #team ].
	kind = 'team-shade' ifTrue: [ ^ #teamShade ].
	^ self error: 'TacVectorArt knows no class ' , kind
]

{ #category : 'accessing' }
TacVectorArt >> height [

	^ viewBox height
]

{ #category : 'accessing' }
TacVectorArt >> origin [

	^ viewBox origin
]

{ #category : 'painting' }
TacVectorArt >> paintOf: aFill [
	"The colour to paint a fill with: its own, or my team's."

	aFill == #team ifTrue: [ ^ teamColor ifNil: [ self class defaultTeamColor ] ].
	aFill == #teamShade ifTrue: [ ^ teamShade ifNil: [ self class defaultTeamColor adjustBrightness: -0.2 ] ].
	^ aFill
]

{ #category : 'reading' }
TacVectorArt >> pathOf: aName with: attributes [
	"The SVG path that draws the shape named aName."

	| number |
	number := [ :key | (attributes at: key ifAbsent: [ self error: 'A <' , aName , '> needs ' , key ]) asNumber ].
	aName = 'path' ifTrue: [ ^ attributes at: 'd' ifAbsent: [ self error: 'A <path> needs d' ] ].
	aName = 'circle' ifTrue: [
		^ self ellipseAt: (number value: 'cx') @ (number value: 'cy') radii: (number value: 'r') @ (number value: 'r') ].
	aName = 'ellipse' ifTrue: [
		^ self ellipseAt: (number value: 'cx') @ (number value: 'cy') radii: (number value: 'rx') @ (number value: 'ry') ].
	aName = 'rect' ifTrue: [
			(attributes includesKey: 'rx') ifTrue: [ self error: 'TacVectorArt reads no rounded <rect>: draw it as a path' ].
			^ self polygonPath:
				  (self
					   rectangleCornersAt: (number value: 'x') @ (number value: 'y')
					   extent: (number value: 'width') @ (number value: 'height')) ].
	^ self polygonPath: (self pointsOf: (attributes at: 'points' ifAbsent: [ self error: 'A <polygon> needs points' ]))
]

{ #category : 'reading' }
TacVectorArt >> pointsOf: aString [

	| numbers |
	numbers := (aString substrings: ' ,') collect: [ :each | each asNumber ].
	numbers size even ifFalse: [ self error: 'Points come in pairs' ].
	^ (1 to: numbers size by: 2) collect: [ :index | (numbers at: index) @ (numbers at: index + 1) ]
]

{ #category : 'reading' }
TacVectorArt >> polygonPath: somePoints [

	^ String streamContents: [ :stream |
			  stream nextPutAll: 'M '.
			  somePoints
				  do: [ :each |
						  stream
							  print: each x;
							  space;
							  print: each y ]
				  separatedBy: [ stream nextPutAll: ' L ' ].
			  stream nextPutAll: ' Z' ]
]

{ #category : 'reading' }
TacVectorArt >> readSvg: aString [

	shapes := OrderedCollection new.
	(aString allRegexMatches: '<[^>]*>') do: [ :each | self readTag: each ].
	viewBox ifNil: [ self error: 'An SVG picture needs a root svg with a viewBox' ].
	shapes := shapes asArray
]

{ #category : 'reading' }
TacVectorArt >> readTag: aTag [

	| name attributes unknown |
	(#( '</' '<!' '<?' ) includes: (aTag first: 2)) ifTrue: [ ^ self ].
	name := (aTag allButFirst collect: [ :each |
			         ('/>' includes: each)
				         ifTrue: [ Character space ]
				         ifFalse: [ each ] ]) substrings first.
	attributes := self attributesOf: aTag.
	name = 'svg' ifTrue: [ ^ self readViewBox: (attributes at: 'viewBox' ifAbsent: [ self error: 'An SVG picture needs a viewBox' ]) ].
	name = 'style' ifTrue: [ ^ self ].
	(self class shapeNames includes: name) ifFalse: [ self error: ('TacVectorArt reads no <{1}> element' format: { name }) ].
	unknown := attributes keys reject: [ :each | self class shapeAttributes includes: each ].
	unknown ifNotEmpty: [ self error: ('TacVectorArt reads no {1} attribute' format: { unknown first }) ].
	shapes add: (TacVectorShape
			 path: (self pathOf: name with: attributes)
			 fill: (self fillOf: attributes)
			 stroke: (self colorOf: (attributes at: 'stroke' ifAbsent: [ 'none' ]))
			 width: (attributes at: 'stroke-width' ifAbsent: [ '1' ]) asNumber
			 opacity: (attributes at: 'opacity' ifAbsent: [ '1' ]) asNumber)
]

{ #category : 'reading' }
TacVectorArt >> readViewBox: aString [

	| numbers |
	numbers := (aString substrings: ' ,') collect: [ :each | each asNumber ].
	numbers size = 4 ifFalse: [ self error: 'A viewBox has 4 numbers' ].
	viewBox := numbers first @ numbers second extent: numbers third @ numbers fourth
]

{ #category : 'reading' }
TacVectorArt >> rectangleCornersAt: anOrigin extent: anExtent [

	^ {
		  anOrigin.
		  (anOrigin + (anExtent x @ 0)).
		  (anOrigin + anExtent).
		  (anOrigin + (0 @ anExtent y)) }
]

{ #category : 'painting' }
TacVectorArt >> setTeamColor: aColor shade: aShade [

	teamColor := aColor.
	teamShade := aShade
]

{ #category : 'accessing' }
TacVectorArt >> shapes [

	^ shapes
]

{ #category : 'accessing' }
TacVectorArt >> teamColor [
	"The colour of the shapes whose class is team, or nil for the default."

	^ teamColor
]

{ #category : 'accessing' }
TacVectorArt >> width [

	^ viewBox width
]

{ #category : 'painting' }
TacVectorArt >> withTeam: aColor [
	"A copy of me painted in aColor where the picture says team, and in a darker shade where it says team-shade."

	^ self copy setTeamColor: aColor shade: (aColor adjustBrightness: -0.2)
]
