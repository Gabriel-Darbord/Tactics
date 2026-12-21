"
I am a grid of square cells, each with a height: the board of a tactics game, without its rules.

Cells are points from 1@1 to width@height; x grows east and y grows south. Distances count cells along the grid (Manhattan). The 4 directions are tried in the order north, east, south, west, so that every search finds the same answer each time. A facing is #north, #east, #south or #west.

I answer geometry (neighbours, distances, the cells a line between two cell centres crosses) and searches: the shortest walk to a goal, and the cells a walk reaches. Which steps a unit may take is a rule of the game: a search gets it as a block.

	| grid |
	grid := TacGrid width: 5 height: 3.
	grid pathFrom: 1@1 until: [ :cell | cell = (5@3) ] within: 10 stepsFrom: [ :cell | grid neighboursOf: cell ] ifFound: [ :walk | walk ] ifNone: [ nil ]
"
Class {
	#name : 'TacGrid',
	#superclass : 'Object',
	#instVars : [
		'width',
		'height',
		'heights'
	],
	#category : 'Tactics-Grid',
	#package : 'Tactics-Grid'
}

{ #category : 'geometry' }
TacGrid class >> directions [
	"The 4 steps, in the order a search tries them: north, east, south, west."

	^ {
		  (0 @ -1).
		  (1 @ 0).
		  (0 @ 1).
		  (-1 @ 0) }
]

{ #category : 'geometry' }
TacGrid class >> facingFrom: aCell toward: anotherCell ifSame: aBlock [
	"The direction from aCell toward anotherCell. The longer axis wins; on a tie, east or west. aBlock answers when both cells are the same."

	| dx dy |
	dx := anotherCell x - aCell x.
	dy := anotherCell y - aCell y.
	(dx = 0 and: [ dy = 0 ]) ifTrue: [ ^ aBlock value ].
	dx abs >= dy abs ifTrue: [
			^ dx > 0
				  ifTrue: [ #east ]
				  ifFalse: [ #west ] ].
	^ dy > 0
		  ifTrue: [ #south ]
		  ifFalse: [ #north ]
]

{ #category : 'geometry' }
TacGrid class >> oppositeOf: aFacing [

	^ #( #south #west #north #east ) at: (#( #north #east #south #west ) indexOf: aFacing)
]

{ #category : 'geometry' }
TacGrid class >> stepFrom: aCell toward: anotherCell ifNotInLine: aBlock [
	"The step of one cell that leads from aCell toward anotherCell, when they share a row or a column; else what aBlock answers, as for the same cell."

	| dx dy |
	dx := anotherCell x - aCell x.
	dy := anotherCell y - aCell y.
	(dx = 0 xor: [ dy = 0 ]) ifFalse: [ ^ aBlock value ].
	^ dx sign @ dy sign
]

{ #category : 'geometry' }
TacGrid class >> stepOf: aFacing [
	"The step of one cell toward aFacing."

	^ self directions at: (#( #north #east #south #west ) indexOf: aFacing)
]

{ #category : 'instance creation' }
TacGrid class >> width: aWidth height: aHeight [
	"A flat grid at height 0."

	^ self new setWidth: aWidth height: aHeight
]

{ #category : 'building' }
TacGrid >> at: aCell putHeight: aNumber [

	heights at: (self indexOf: aCell) put: aNumber
]

{ #category : 'building' }
TacGrid >> beReadOnly [
	"A battle's grid never changes."

	self beReadOnlyObject.
	heights beReadOnlyObject
]

{ #category : 'geometry' }
TacGrid >> cellsBetween: aCell and: anotherCell [
	"The cells, in reading order, whose square the line between the centres of aCell and anotherCell passes through: inside, not only along an edge or at a corner. aCell and anotherCell are left out. The line from anotherCell to aCell crosses the same cells."

	| cells |
	cells := OrderedCollection new.
	(aCell y min: anotherCell y) to: (aCell y max: anotherCell y) do: [ :y |
			(aCell x min: anotherCell x) to: (aCell x max: anotherCell x) do: [ :x |
					| cell |
					cell := x @ y.
					(cell ~= aCell and: [ cell ~= anotherCell and: [ self lineFrom: aCell to: anotherCell crosses: cell ] ]) ifTrue: [
						cells add: cell ] ] ].
	^ cells
]

{ #category : 'enumerating' }
TacGrid >> cellsDo: aBlock [
	"Every cell of the grid, in reading order: row by row from the top, each row from the left."

	1 to: height do: [ :y | 1 to: width do: [ :x | aBlock value: x @ y ] ]
]

{ #category : 'geometry' }
TacGrid >> cellsSeenFrom: someCells within: aRange unless: aBlock [
	"The cells within aRange of one of someCells along the grid, whose line from that cell crosses no cell for which aBlock answers true (see cellsBetween:and:). aBlock takes the crossed cell, then both ends of the line. someCells are seen too. A game makes fog of war with it."

	| seen |
	seen := Set withAll: someCells.
	someCells do: [ :from |
			self cellsDo: [ :cell |
					((seen includes: cell) not and: [
							 (self distanceFrom: from to: cell) <= aRange and: [
								 (self cellsBetween: from and: cell) noneSatisfy: [ :crossed | aBlock value: crossed value: from value: cell ] ] ])
						ifTrue: [ seen add: cell ] ] ].
	^ seen
]

{ #category : 'searching' }
TacGrid >> cellsWithin: maxSteps of: aCell stepsFrom: aStepsBlock [
	"The cells that a walk of maxSteps steps or fewer from aCell reaches, aCell left out. aStepsBlock answers the cells one step from a cell."

	| reached frontier |
	reached := Set with: aCell.
	frontier := { aCell }.
	maxSteps timesRepeat: [
			frontier := Array streamContents: [ :stream |
					            frontier do: [ :cell |
							            (aStepsBlock value: cell) do: [ :each |
									            (reached includes: each) ifFalse: [
											            reached add: each.
											            stream nextPut: each ] ] ] ] ].
	^ reached copyWithout: aCell
]

{ #category : 'geometry' }
TacGrid >> distanceFrom: aCell to: anotherCell [
	"The number of cells along the grid."

	^ (aCell x - anotherCell x) abs + (aCell y - anotherCell y) abs
]

{ #category : 'accessing' }
TacGrid >> height [

	^ height
]

{ #category : 'accessing' }
TacGrid >> heightAt: aCell [

	^ heights at: (self indexOf: aCell)
]

{ #category : 'testing' }
TacGrid >> includes: aCell [
	"A cell is a point with whole coordinates inside the grid. Actions arrive as data, so anything else, nil included, is outside."

	^ aCell isPoint and: [
		  aCell x isInteger and: [ aCell y isInteger and: [ (aCell x between: 1 and: width) and: [ aCell y between: 1 and: height ] ] ] ]
]

{ #category : 'private' }
TacGrid >> indexOf: aCell [

	(self includes: aCell) ifFalse: [ self error: ('The cell {1} is outside the map' format: { aCell }) ].
	^ aCell y - 1 * width + aCell x
]

{ #category : 'geometry' }
TacGrid >> lineFrom: aCell to: anotherCell crosses: aSquareCell [
	"Whether some point of the line between the centres of aCell and anotherCell lies strictly inside the square of aSquareCell. The line is aCell + (t * (anotherCell - aCell)), t from 0 to 1, and fractions keep the answer exact."

	| delta alongX alongY |
	delta := anotherCell - aCell.
	alongX := self rangeOfT: aCell x by: delta x inside: aSquareCell x.
	alongY := self rangeOfT: aCell y by: delta y inside: aSquareCell y.
	^ ((alongX first max: alongY first) max: 0) < ((alongX last min: alongY last) min: 1)
]

{ #category : 'geometry' }
TacGrid >> neighboursOf: aCell [
	"The cells of the grid next to aCell, always in the order north, east, south, west."

	^ (self class directions collect: [ :each | aCell + each ]) select: [ :each | self includes: each ]
]

{ #category : 'searching' }
TacGrid >> pathFrom: aCell until: aGoalBlock within: maxSteps stepsFrom: aStepsBlock ifFound: foundBlock ifNone: noneBlock [
	"Search breadth first, one step further at each round, so that the walk found is a shortest one. aStepsBlock answers the cells one step from a cell, in the order to try them; the same steps find the same walk each time. Walks longer than maxSteps are not searched. foundBlock gets the cells of the walk, aCell left out."

	| cameFrom frontier steps |
	cameFrom := Dictionary new.
	cameFrom at: aCell put: aCell.
	frontier := OrderedCollection with: aCell.
	steps := 0.
	[ frontier isEmpty ] whileFalse: [
			| next |
			next := OrderedCollection new.
			frontier do: [ :cell |
					(aGoalBlock value: cell) ifTrue: [ ^ foundBlock value: (self walkTo: cell from: aCell along: cameFrom) ].
					steps < maxSteps ifTrue: [
							(aStepsBlock value: cell) do: [ :each |
									(cameFrom includesKey: each) ifFalse: [
											cameFrom at: each put: cell.
											next addLast: each ] ] ] ].
			frontier := next.
			steps := steps + 1 ].
	^ noneBlock value
]

{ #category : 'printing' }
TacGrid >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: width;
		nextPut: $x;
		print: height;
		nextPut: $)
]

{ #category : 'geometry' }
TacGrid >> rangeOfT: aStart by: aDelta inside: aCentre [
	"The open range of t, as its two ends, for which aStart + (t * aDelta) lies strictly between aCentre - 1/2 and aCentre + 1/2. An empty range answers its ends in the wrong order."

	| entry exit |
	aDelta = 0 ifTrue: [
			^ aStart = aCentre
				  ifTrue: [ #( -1 2 ) ]
				  ifFalse: [ #( 1 0 ) ] ].
	entry := aCentre - (1 / 2) - aStart / aDelta.
	exit := aCentre + (1 / 2) - aStart / aDelta.
	^ {
		  (entry min: exit).
		  (entry max: exit) }
]

{ #category : 'initialization' }
TacGrid >> setWidth: aWidth height: aHeight [

	width := aWidth.
	height := aHeight.
	heights := Array new: aWidth * aHeight withAll: 0
]

{ #category : 'private' }
TacGrid >> walkTo: aCell from: startCell along: cameFrom [
	"The cells from startCell to aCell, startCell left out, following cameFrom back from aCell."

	| walk cell |
	walk := OrderedCollection new.
	cell := aCell.
	[ cell = startCell ] whileFalse: [
			walk addFirst: cell.
			cell := cameFrom at: cell ].
	^ walk asArray
]

{ #category : 'accessing' }
TacGrid >> width [

	^ width
]
