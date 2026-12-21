"
I rate teams against house teams. The house teams play a TacTournament; their ratings are those that best explain the results (TacRating ratingsOf:from:). A team's rating is its performance against them, on the same maps (rate:).

	(TacLadder tournament: aTournament) rate: aTeam.

The tournament makes the matches, so I work for any game whose tournament does.
"
Class {
	#name : 'TacLadder',
	#superclass : 'Object',
	#instVars : [
		'ratings',
		'tournament'
	],
	#category : 'Tactics-Rating',
	#package : 'Tactics-Rating'
}

{ #category : 'instance creation' }
TacLadder class >> tournament: aTournament [
	"A ladder whose house teams are those of aTournament, on its maps."

	^ self new setTournament: aTournament
]

{ #category : 'accessing' }
TacLadder >> houseMatchCount [
	"How many matches rating the house teams plays."

	^ tournament matches size
]

{ #category : 'accessing' }
TacLadder >> houseResults [
	"The matches the house teams played against each other, once rated."

	^ tournament results
]

{ #category : 'accessing' }
TacLadder >> houseTeams [

	^ tournament teams
]

{ #category : 'accessing' }
TacLadder >> houseTeamsByRating [
	"The house teams, the best rated first, then by name."

	^ self houseTeams asArray sorted: [ :a :b |
		  (self ratingOf: a) > (self ratingOf: b) or: [ (self ratingOf: a) = (self ratingOf: b) and: [ a name <= b name ] ] ]
]

{ #category : 'testing' }
TacLadder >> isRated [
	"Whether the house teams have their ratings."

	^ ratings isNotNil
]

{ #category : 'accessing' }
TacLadder >> maps [

	^ tournament maps
]

{ #category : 'accessing' }
TacLadder >> matchCountOf: aTeam [
	"How many matches rating aTeam plays, once the house teams are rated (see rate:do:)."

	^ (self houseTeams count: [ :each | each name ~= aTeam name ]) * 2 * self maps size
]

{ #category : 'rating' }
TacLadder >> rate: aTeam [

	^ self rate: aTeam do: [ :result |  ]
]

{ #category : 'rating' }
TacLadder >> rate: aTeam do: aBlock [
	"Play aTeam against every house team on every map, once on each side, giving each result to aBlock once it is played. Answer aTeam rated by those results, against the ratings of the house teams. A house team does not play the house team of its name: a name chooses a team."

	| results games |
	aTeam canFight ifFalse: [ ^ self error: ('{1} cannot fight' format: { aTeam name }) ].
	self ratings.
	results := OrderedCollection new.
	self maps do: [ :map |
			self houseTeams reject: [ :each | each name = aTeam name ] thenDo: [ :house |
					{
						(tournament matchOf: aTeam against: house on: map).
						(tournament matchOf: house against: aTeam on: map) } do: [ :match |
							results add: match play.
							aBlock value: results last ] ] ].
	games := results collect: [ :each | (self ratingOf: (each match opponentOf: aTeam)) -> (each scoreFor: aTeam) ].
	^ TacRatedTeam team: aTeam rating: (TacRating performanceFrom: games) rounded results: results
]

{ #category : 'rating' }
TacLadder >> rateHouseTeamsDo: aBlock [
	"Play every match among the house teams, giving each result to aBlock once it is played, and rate them. Answer their ratings."

	tournament runDo: aBlock.
	^ ratings := TacRating ratingsOf: tournament teams from: tournament results
]

{ #category : 'accessing' }
TacLadder >> ratingOf: aHouseTeam [

	^ self ratings at: aHouseTeam
]

{ #category : 'accessing' }
TacLadder >> ratings [
	"A dictionary from each house team to its rating. The first call plays every match among them."

	^ ratings ifNil: [ self rateHouseTeamsDo: [ :result |  ] ]
]

{ #category : 'initialization' }
TacLadder >> setTournament: aTournament [

	tournament := aTournament
]
