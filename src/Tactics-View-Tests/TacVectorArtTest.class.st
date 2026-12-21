"
I test TacVectorArt: what part of SVG it reads, and how it draws it.
"
Class {
	#name : 'TacVectorArtTest',
	#superclass : 'TestCase',
	#category : 'Tactics-View-Tests',
	#package : 'Tactics-View-Tests'
}

{ #category : 'running' }
TacVectorArtTest >> svgWith: someLines [

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20">';
				  cr.
			  someLines do: [ :each |
					  stream
						  nextPutAll: each;
						  cr ].
			  stream nextPutAll: '</svg>' ]
]

{ #category : 'tests' }
TacVectorArtTest >> testATeamShapeTakesTheTeamsColours [

	| art red |
	art := TacVectorArt fromSvg:
		       (self svgWith: #( '<path d="M0 0L4 0L4 4Z" class="team"/>' '<path d="M0 0L4 4L0 4Z" class="team-shade"/>' )).
	self assert: (art paintOf: art shapes first fill) equals: TacVectorArt defaultTeamColor.
	red := art withTeam: Color red.
	self assert: (red paintOf: red shapes first fill) equals: Color red.
	self assert: (red paintOf: red shapes last fill) brightness < Color red brightness.
	self assert: (art paintOf: art shapes first fill) equals: TacVectorArt defaultTeamColor
]

{ #category : 'tests' }
TacVectorArtTest >> testAnythingOutsideItsPartOfSvgIsAnError [

	self should: [ TacVectorArt fromSvg: (self svgWith: #( '<g fill="#ff0000"/>' )) ] raise: Error.
	self should: [ TacVectorArt fromSvg: (self svgWith: #( '<path d="M0 0L4 4Z" transform="scale(2)"/>' )) ] raise: Error.
	self should: [ TacVectorArt fromSvg: (self svgWith: #( '<path d="M0 0L4 4Z" fill="red"/>' )) ] raise: Error.
	self should: [ TacVectorArt fromSvg: (self svgWith: #( '<path d="M0 0L4 4Z" class="shiny"/>' )) ] raise: Error.
	self should: [ TacVectorArt fromSvg: '<path d="M0 0L4 4Z"/>' ] raise: Error
]

{ #category : 'tests' }
TacVectorArtTest >> testItDrawsAtTheHeightAsked [

	| art form |
	art := TacVectorArt fromSvg: (self svgWith: #( '<rect x="0" y="0" width="10" height="10" fill="#ff0000"/>' )).
	form := art asFormOfHeight: 40.
	self assert: form extent equals: 40 @ 40.
	self assert: (form colorAt: 15 @ 15) equals: Color red.
	self assert: (form colorAt: 25 @ 25) isTransparent
]

{ #category : 'tests' }
TacVectorArtTest >> testItDrawsEachShapeWhereItsPathSays [

	| form |
	form := (TacVectorArt fromSvg: (self svgWith:
			          #( '<rect x="0" y="0" width="10" height="10" fill="#ff0000"/>'
			             '<circle cx="15" cy="15" r="3" fill="#0000ff"/>' ))) asElement aeAsForm.
	self assert: form extent equals: 20 @ 20.
	self assert: (form colorAt: 5 @ 5) equals: Color red.
	self assert: (form colorAt: 15 @ 15) equals: Color blue.
	self assert: (form colorAt: 15 @ 5) isTransparent
]

{ #category : 'tests' }
TacVectorArtTest >> testItReadsTheShapesOfItsPartOfSvg [

	| art |
	art := TacVectorArt fromSvg: (self svgWith:
			        #( '<style>.team{fill:#3b78d8}</style>' '<path d="M0 0L4 0L4 4Z" fill="#ff0000" stroke="#000000" stroke-width="2"/>'
			           '<circle cx="5" cy="5" r="3" fill="#00ff00"/>' '<ellipse cx="10" cy="5" rx="4" ry="2" fill="none" stroke="#000000"/>'
			           '<rect x="1" y="2" width="3" height="4" fill="#0000ff"/>' '<polygon points="0,0 2,0 2,2" fill="#ffffff" opacity="0.8"/>' )).
	self assert: art extent equals: 20 @ 20.
	self
		assert: (art shapes collect: [ :each | each pathString ])
		equals: #( 'M0 0L4 0L4 4Z' 'M 2 5 A 3 3 0 1 0 8 5 A 3 3 0 1 0 2 5 Z' 'M 6 5 A 4 2 0 1 0 14 5 A 4 2 0 1 0 6 5 Z'
			   'M 1 2 L 4 2 L 4 6 L 1 6 Z' 'M 0 0 L 2 0 L 2 2 Z' ).
	self assert: art shapes first fill equals: Color red.
	self assert: art shapes first stroke equals: Color black.
	self assert: (art shapes at: 3) fill isNil
]
