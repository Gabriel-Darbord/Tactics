"
I am what a unit does, as data: TacBattle>>apply: takes me. I check myself against the battle (checkIn:, which changes nothing and signals TacIllegalAction), then apply myself (applyIn:), recording events.

An AI sends me to the battle through TacAIRunner, which takes only the classes the battle names and keeps a copy of me (copyForBattleIfBroken:), so that an AI can change nothing after sending me. Two actions with the same fields are equal.
"
Class {
	#name : 'TacAction',
	#superclass : 'Object',
	#category : 'Tactics-Core',
	#package : 'Tactics-Core'
}

{ #category : 'instance creation' }
TacAction class >> fromFields: someFields [
	"A new action from what fields answers, as it comes from an AI in another VM (see TacRemoteRunner). What someFields holds may be wrong: copyForBattleIfBroken: checks it then."

	^ self subclassResponsibility
]

{ #category : 'comparing' }
TacAction >> = anObject [

	^ self class = anObject class and: [ self fields = anObject fields ]
]

{ #category : 'battle' }
TacAction >> applyIn: aBattle [
	"Change the battle. It has checked me already."

	self subclassResponsibility
]

{ #category : 'battle' }
TacAction >> checkIn: aBattle [
	"Signal a TacIllegalAction when the battle cannot apply me. Change nothing."

	self subclassResponsibility
]

{ #category : 'copying' }
TacAction >> copyForBattleIfBroken: aBlock [
	"A new action like me, made of new strings and points, for the battle to apply and keep: the AI that sent me can change nothing in it. Answer what aBlock answers when my fields are not what my instance creation method takes."

	^ self subclassResponsibility
]

{ #category : 'copying' }
TacAction >> copyOfCell: aPoint ifBroken: aBlock [
	"A new point like aPoint, which must be a point of small integers."

	(aPoint class == Point and: [ aPoint x class == SmallInteger and: [ aPoint y class == SmallInteger ] ]) ifFalse: [
		^ aBlock value ].
	^ aPoint x @ aPoint y
]

{ #category : 'copying' }
TacAction >> copyOfName: aString ifBroken: aBlock [
	"A new string like aString, which must be a string of the system's own classes: a string class of the AI's would run its code here, in the battle's process."

	(TacAIRunner textClasses includes: aString class) ifFalse: [ ^ aBlock value ].
	^ String withAll: aString
]

{ #category : 'printing' }
TacAction >> describeOn: aStream [

	self subclassResponsibility
]

{ #category : 'comparing' }
TacAction >> fields [
	"What tells two actions apart."

	^ self subclassResponsibility
]

{ #category : 'comparing' }
TacAction >> hash [

	^ self fields hash
]

{ #category : 'printing' }
TacAction >> printOn: aStream [

	self describeOn: aStream
]
