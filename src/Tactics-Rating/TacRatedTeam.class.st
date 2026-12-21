"
I am what TacLadder>>rate: answers: a team, its rating, and the results of the matches it was rated by.
"
Class {
	#name : 'TacRatedTeam',
	#superclass : 'Object',
	#instVars : [
		'team',
		'rating',
		'results'
	],
	#category : 'Tactics-Rating',
	#package : 'Tactics-Rating'
}

{ #category : 'instance creation' }
TacRatedTeam class >> team: aTeam rating: anInteger results: someResults [

	^ self new setTeam: aTeam rating: anInteger results: someResults
]

{ #category : 'printing' }
TacRatedTeam >> printOn: aStream [

	| standing |
	standing := self standing.
	aStream
		print: team;
		nextPutAll: ': rated ';
		print: rating;
		nextPutAll: ' (';
		print: standing won;
		nextPutAll: ' won, ';
		print: standing drawn;
		nextPutAll: ' drawn, ';
		print: standing lost;
		nextPutAll: ' lost)'
]

{ #category : 'accessing' }
TacRatedTeam >> rating [

	^ rating
]

{ #category : 'accessing' }
TacRatedTeam >> results [
	"The matches I was rated by, in the order they were played."

	^ results
]

{ #category : 'initialization' }
TacRatedTeam >> setTeam: aTeam rating: anInteger results: someResults [

	team := aTeam.
	rating := anInteger.
	results := someResults asArray
]

{ #category : 'accessing' }
TacRatedTeam >> standing [
	"My wins, draws and losses in those matches."

	| standing |
	standing := TacStanding team: team.
	results do: [ :each | standing add: (each outcomeFor: team) ].
	^ standing
]

{ #category : 'accessing' }
TacRatedTeam >> team [

	^ team
]
