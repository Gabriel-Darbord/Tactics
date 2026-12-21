"
I play every team against every other on every map, once on each side. A win gives 3 points, a draw 1 (TacStanding).

A game subclasses me to make its matches: matchOf:against:on:. A team answers name and canFight; a map answers canBeFoughtOn. A match answers play, which answers its result, involves: and opponentOf:; a result answers match, outcomeFor: (#won, #drawn or #lost) and scoreFor: (1, 1/2 or 0).
"
Class {
	#name : 'TacTournament',
	#superclass : 'Object',
	#instVars : [
		'teams',
		'maps',
		'results'
	],
	#category : 'Tactics-Rating',
	#package : 'Tactics-Rating'
}

{ #category : 'instance creation' }
TacTournament class >> teams: someTeams maps: someMaps [
	"There must be two teams and a map, and every team must be able to fight, and anyone on every map."

	someTeams size < 2 ifTrue: [ self error: 'A tournament needs two teams' ].
	(someTeams allSatisfy: [ :each | each canFight ]) ifFalse: [ self error: 'Every team of a tournament must be able to fight' ].
	someMaps ifEmpty: [ self error: 'A tournament needs a map' ].
	(someMaps allSatisfy: [ :each | each canBeFoughtOn ]) ifFalse: [
		self error: 'Anyone must be able to fight on every map of a tournament' ].
	^ self new setTeams: someTeams maps: someMaps
]

{ #category : 'accessing' }
TacTournament >> maps [

	^ maps
]

{ #category : 'accessing' }
TacTournament >> matchOf: aTeam against: anotherTeam on: aMap [
	"The match of aTeam, on the first side, against anotherTeam on aMap."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
TacTournament >> matches [
	"Every team against every other on every map, once on each side, map by map."

	^ Array streamContents: [ :stream |
			  maps do: [ :map |
				  teams do: [ :each |
					  teams do: [ :other | each == other ifFalse: [ stream nextPut: (self matchOf: each against: other on: map) ] ] ] ] ]
]

{ #category : 'accessing' }
TacTournament >> results [
	"The matches played so far, in the order of matches."

	^ results asArray
]

{ #category : 'playing' }
TacTournament >> run [
	"Play every match."

	self runDo: [ :result |  ]
]

{ #category : 'playing' }
TacTournament >> runDo: aBlock [
	"Play every match, and give each result to aBlock once it is played."

	results := OrderedCollection new.
	self matches do: [ :each |
			results add: each play.
			aBlock value: results last ]
]

{ #category : 'initialization' }
TacTournament >> setTeams: someTeams maps: someMaps [

	teams := someTeams asArray.
	maps := someMaps asArray.
	results := OrderedCollection new
]

{ #category : 'accessing' }
TacTournament >> standings [
	"A line per team, by points, then wins, then name."

	| standings |
	standings := teams collect: [ :each | TacStanding team: each ].
	results do: [ :result |
		standings do: [ :each | (result match involves: each team) ifTrue: [ each add: (result outcomeFor: each team) ] ] ].
	^ standings sorted: [ :a :b | a precedes: b ]
]

{ #category : 'accessing' }
TacTournament >> teams [

	^ teams
]
