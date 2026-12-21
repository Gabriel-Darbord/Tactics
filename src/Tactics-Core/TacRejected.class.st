"
The battle refused an action, for a reason, and changed nothing. TacBattle>>apply: answers me, but I stay out of the battle's log.
"
Class {
	#name : 'TacRejected',
	#superclass : 'TacEvent',
	#instVars : [
		'action',
		'reason'
	],
	#category : 'Tactics-Core',
	#package : 'Tactics-Core'
}

{ #category : 'instance creation' }
TacRejected class >> action: anAction reason: aString [

	^ self new setAction: anAction reason: aString
]

{ #category : 'accessing' }
TacRejected >> action [

	^ action
]

{ #category : 'printing' }
TacRejected >> describeOn: aStream [

	aStream
		nextPutAll: 'Rejected: ';
		print: action;
		nextPutAll: ': ';
		nextPutAll: reason
]

{ #category : 'testing' }
TacRejected >> isRejected [

	^ true
]

{ #category : 'accessing' }
TacRejected >> reason [

	^ reason
]

{ #category : 'initialization' }
TacRejected >> setAction: anAction reason: aString [

	action := anAction.
	reason := aString
]
