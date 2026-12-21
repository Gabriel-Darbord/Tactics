"
I am a team's line in a tournament's standings: its wins, draws and losses, and its points.
"
Class {
	#name : 'TacStanding',
	#superclass : 'Object',
	#instVars : [
		'team',
		'won',
		'drawn',
		'lost'
	],
	#category : 'Tactics-Rating',
	#package : 'Tactics-Rating'
}

{ #category : 'instance creation' }
TacStanding class >> team: aTeam [

	^ self new setTeam: aTeam
]

{ #category : 'counting' }
TacStanding >> add: anOutcome [
	"Count #won, #drawn or #lost."

	anOutcome = #won ifTrue: [ ^ won := won + 1 ].
	anOutcome = #drawn ifTrue: [ ^ drawn := drawn + 1 ].
	anOutcome = #lost ifTrue: [ ^ lost := lost + 1 ].
	self error: 'An outcome is #won, #drawn or #lost'
]

{ #category : 'accessing' }
TacStanding >> drawn [

	^ drawn
]

{ #category : 'accessing' }
TacStanding >> lost [

	^ lost
]

{ #category : 'accessing' }
TacStanding >> played [

	^ won + drawn + lost
]

{ #category : 'accessing' }
TacStanding >> points [
	"3 for a win, 1 for a draw."

	^ won * 3 + drawn
]

{ #category : 'comparing' }
TacStanding >> precedes: aStanding [
	"Whether I come first in the standings: more points, then more wins, then the name."

	self points = aStanding points ifFalse: [ ^ self points > aStanding points ].
	won = aStanding won ifFalse: [ ^ won > aStanding won ].
	^ team name <= aStanding team name
]

{ #category : 'printing' }
TacStanding >> printOn: aStream [

	aStream
		print: team;
		nextPutAll: ': ';
		print: self points;
		nextPutAll: ' points (';
		print: won;
		nextPutAll: ' won, ';
		print: drawn;
		nextPutAll: ' drawn, ';
		print: lost;
		nextPutAll: ' lost)'
]

{ #category : 'initialization' }
TacStanding >> setTeam: aTeam [

	team := aTeam.
	won := 0.
	drawn := 0.
	lost := 0
]

{ #category : 'accessing' }
TacStanding >> team [

	^ team
]

{ #category : 'accessing' }
TacStanding >> won [

	^ won
]
