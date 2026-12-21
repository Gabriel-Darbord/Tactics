"
I play a recorded battle again, without its AIs: for each turn, the messages the AI's turn was first played with, which a TacPlayback gives me (see TacAIController>>recordingIn:). All the units of the battle share me, as their turns come in one stream.
"
Class {
	#name : 'TacReplayController',
	#superclass : 'TacController',
	#instVars : [
		'playback'
	],
	#category : 'Tactics-Core',
	#package : 'Tactics-Core'
}

{ #category : 'instance creation' }
TacReplayController class >> of: aRecord [
	"aRecord holds, for each turn, the unit's name and the messages of its turn, as an association (see TacAIController>>recordingIn:)."

	^ self on: (TacPlayback on: aRecord)
]

{ #category : 'instance creation' }
TacReplayController class >> on: aPlayback [

	^ self new setPlayback: aPlayback
]

{ #category : 'testing' }
TacReplayController >> isAutomatic [

	^ true
]

{ #category : 'playing' }
TacReplayController >> playTurnOf: aUnit in: aBattle [
	"Play the next recorded turn, which must be one of aUnit."

	^ TacAIRunner replay: (playback nextTurnOf: aUnit) of: aUnit in: aBattle
]

{ #category : 'accessing' }
TacReplayController >> playback [

	^ playback
]

{ #category : 'printing' }
TacReplayController >> printOn: aStream [

	aStream nextPutAll: 'Replay'
]

{ #category : 'initialization' }
TacReplayController >> setPlayback: aPlayback [

	playback := aPlayback
]
