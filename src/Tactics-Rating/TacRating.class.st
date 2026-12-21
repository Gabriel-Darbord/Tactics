"
I hold the Elo arithmetic of ratings, on my class side. A game is an association: the opponent's rating -> the score made against it, 1 for a win, 1/2 for a draw, 0 for a loss.

	TacRating expectedScoreOf: 1200 against: 1000.
	TacRating performanceFrom: { 1000 -> 1. 1000 -> (1 / 2). 1200 -> 0 }
"
Class {
	#name : 'TacRating',
	#superclass : 'Object',
	#category : 'Tactics-Rating',
	#package : 'Tactics-Rating'
}

{ #category : 'computing' }
TacRating class >> expectedScoreOf: aRating against: anotherRating [
	"What the Elo model expects a team of aRating to score against one of anotherRating: 1/2 when they are equal, about 10 times as much as its opponent 400 points above it."

	^ 1 / (1 + (10.0 raisedTo: anotherRating - aRating / 400))
]

{ #category : 'rules' }
TacRating class >> maxRounds [
	"The ratings of the house teams settle in a few hundred rounds."

	^ 10000
]

{ #category : 'computing' }
TacRating class >> performanceFrom: someGames [
	"The rating at which the Elo model expects the score made in someGames, the virtual draw against priorRating included. Found by halving an interval far wider than any rating."

	| games target low high |
	games := someGames asArray copyWith: self priorRating -> (1 / 2).
	target := games inject: 0 into: [ :sum :each | sum + each value ].
	low := self priorRating - 5000.
	high := self priorRating + 5000.
	50 timesRepeat: [
			| middle |
			middle := low + high / 2.
			(games inject: 0 into: [ :sum :each | sum + (self expectedScoreOf: middle against: each key) ]) < target
				ifTrue: [ low := middle ]
				ifFalse: [ high := middle ] ].
	^ low + high / 2
]

{ #category : 'rules' }
TacRating class >> priorRating [
	"Every team gets a virtual draw against a team of this rating, so that no rating is infinite, and ratings sit around it."

	^ 1000
]

{ #category : 'computing' }
TacRating class >> ratingsOf: someTeams from: someResults [
	"A dictionary from each of someTeams to the whole rating that best explains someResults, its matches against each other. Each team's rating is its performance against the others' ratings, found again until none moves by a millionth of a point: the steps shrink slowly for a team far from the others, so a larger step could leave a rating a point off once rounded."

	| games ratings |
	games := someTeams collect: [ :team |
			         team -> (someResults
				          select: [ :each | each match involves: team ]
				          thenCollect: [ :each | (each match opponentOf: team) -> (each scoreFor: team) ]) ].
	ratings := Dictionary new.
	someTeams do: [ :each | ratings at: each put: self priorRating ].
	self maxRounds timesRepeat: [
			| next |
			next := Dictionary new.
			games do: [ :each |
				next at: each key put: (self performanceFrom: (each value collect: [ :game | (ratings at: game key) -> game value ])) ].
			(someTeams allSatisfy: [ :each | ((next at: each) - (ratings at: each)) abs < 1.0e-6 ]) ifTrue: [
				^ next collect: [ :each | each rounded ] ].
			ratings := next ].
	^ self error: ('The ratings did not settle in {1} rounds' format: { self maxRounds })
]
