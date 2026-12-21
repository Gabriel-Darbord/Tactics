"
I test the geometry and the searches of TacGrid.
"
Class {
	#name : 'TacGridTest',
	#superclass : 'TestCase',
	#category : 'Tactics-Tests',
	#package : 'Tactics-Tests'
}

{ #category : 'running' }
TacGridTest >> grid [

	^ TacGrid width: 5 height: 4
]

{ #category : 'tests' }
TacGridTest >> testAFloodReachesTheCellsWithinItsSteps [

	| grid |
	grid := self grid.
	self
		assert: (grid cellsWithin: 1 of: 2 @ 2 stepsFrom: [ :cell | grid neighboursOf: cell ])
		equals: (grid neighboursOf: 2 @ 2) asSet.
	self assert: (grid cellsWithin: 2 of: 1 @ 1 stepsFrom: [ :cell | grid neighboursOf: cell ]) size equals: 5
]

{ #category : 'tests' }
TacGridTest >> testALineCrossesTheCellsBetweenTwoCentres [
	"A diagonal line passes through the corners of the cells beside it, not inside them."

	self assert: (self grid cellsBetween: 1 @ 1 and: 3 @ 1) asArray equals: { (2 @ 1) }.
	self assert: (self grid cellsBetween: 1 @ 1 and: 3 @ 3) asArray equals: { (2 @ 2) }.
	self assert: (self grid cellsBetween: 1 @ 1 and: 3 @ 2) asArray equals: {
			(2 @ 1).
			(2 @ 2) }
]

{ #category : 'tests' }
TacGridTest >> testASearchFindsAShortestWalkWithTheStepsItIsGiven [
	"A wall on column 3, open on the last row, makes the walk go around it."

	| grid walk |
	grid := self grid.
	walk := grid
		        pathFrom: 1 @ 1
		        until: [ :cell | cell = (5 @ 1) ]
		        within: 10
		        stepsFrom: [ :cell | (grid neighboursOf: cell) reject: [ :each | each x = 3 and: [ each y < 4 ] ] ]
		        ifFound: [ :cells | cells ]
		        ifNone: [ nil ].
	self assert: walk size equals: 10.
	self assert: walk last equals: 5 @ 1.
	self assert: (walk includes: 3 @ 4)
]

{ #category : 'tests' }
TacGridTest >> testASearchStopsAtItsLimit [

	| grid |
	grid := self grid.
	self
		assert: (grid
				 pathFrom: 1 @ 1
				 until: [ :cell | cell = (5 @ 1) ]
				 within: 9
				 stepsFrom: [ :cell | (grid neighboursOf: cell) reject: [ :each | each x = 3 and: [ each y < 4 ] ] ]
				 ifFound: [ :cells | cells ]
				 ifNone: [ #none ])
		equals: #none
]

{ #category : 'tests' }
TacGridTest >> testDistancesCountCellsAlongTheGrid [

	self assert: (self grid distanceFrom: 1 @ 1 to: 4 @ 3) equals: 5.
	self assert: (self grid distanceFrom: 2 @ 2 to: 2 @ 2) equals: 0
]

{ #category : 'tests' }
TacGridTest >> testFacingFollowsTheLongerAxis [

	self assert: (TacGrid facingFrom: 1 @ 1 toward: 3 @ 2 ifSame: [ nil ]) equals: #east.
	self assert: (TacGrid facingFrom: 2 @ 2 toward: 2 @ 1 ifSame: [ nil ]) equals: #north.
	self assert: (TacGrid facingFrom: 2 @ 2 toward: 1 @ 3 ifSame: [ nil ]) equals: #west.
	self assert: (TacGrid facingFrom: 2 @ 2 toward: 2 @ 2 ifSame: [ #same ]) equals: #same.
	self assert: (TacGrid stepOf: #south) equals: 0 @ 1
]

{ #category : 'tests' }
TacGridTest >> testNeighboursComeNorthEastSouthWest [

	self assert: (self grid neighboursOf: 2 @ 2) equals: {
			(2 @ 1).
			(3 @ 2).
			(2 @ 3).
			(1 @ 2) }.
	self assert: (self grid neighboursOf: 1 @ 1) equals: {
			(2 @ 1).
			(1 @ 2) }
]
