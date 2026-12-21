"
I am a fight as a record and a way to start it again. The engine is deterministic, so I rebuild the battle at any turn: battleAt: replays the record without the AIs. branchAt: leaves the record at a turn: the AIs relive the turns before it, then play live, and the branch records them.

My starter is a block that answers a fresh battle. It takes a block that answers the controller of each unit, given the controller of its AI (a TacAIController). The game knows which AI plays which unit; I only choose what plays it.

	TacReplay record: aRecord starting: [ :controlling | aGame newBattleWith: [ :unit | controlling value: (TacAIController ai: unit aiClass) ] ]
"
Class {
	#name : 'TacReplay',
	#superclass : 'Object',
	#instVars : [
		'record',
		'starter'
	],
	#category : 'Tactics-Core',
	#package : 'Tactics-Core'
}

{ #category : 'instance creation' }
TacReplay class >> record: aRecord starting: aBlock [
	"aRecord holds, for each turn, the unit's name and the messages of its turn. aBlock answers a fresh battle, given a block that answers the controller of each unit from the controller of its AI."

	^ self new setRecord: aRecord starter: aBlock
]

{ #category : 'playing' }
TacReplay >> battleAt: anInteger [
	"A fresh battle, after the first anInteger turns of the record, played again without the AIs. Its units go on with the turns after, to the end of the record."

	| controller battle |
	controller := TacReplayController of: record.
	battle := starter value: [ :ai | controller ].
	anInteger timesRepeat: [ battle playTurn ].
	^ battle
]

{ #category : 'playing' }
TacReplay >> branchAt: anInteger [
	"A fresh battle at turn anInteger that goes on live: its AIs relive the first anInteger turns of the record, then play for real. The branch records them all."

	| playback branchRecord battle |
	playback := TacPlayback on: (record first: anInteger).
	branchRecord := OrderedCollection new.
	battle := starter value: [ :ai |
			          ai
				          following: playback;
				          recordingIn: branchRecord;
				          yourself ].
	anInteger timesRepeat: [ battle playTurn ].
	^ TacBranch battle: battle replay: (TacReplay record: branchRecord starting: starter) differences: playback differences
]

{ #category : 'printing' }
TacReplay >> printOn: aStream [

	aStream
		nextPutAll: 'Replay of ';
		print: record size;
		nextPutAll: ' turns'
]

{ #category : 'accessing' }
TacReplay >> record [
	"For each turn, the unit's name and the messages of its turn. A branch's grows as its battle plays."

	^ record
]

{ #category : 'initialization' }
TacReplay >> setRecord: aRecord starter: aBlock [

	record := aRecord.
	starter := aBlock
]

{ #category : 'accessing' }
TacReplay >> size [
	"How many turns are recorded."

	^ record size
]
