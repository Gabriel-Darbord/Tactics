"
I am something that happened in a battle. TacBattle>>apply: answers the events an action caused, and the battle keeps them all in its log, read-only. A view plays them back; a replay makes them again.

A game's events are my subclasses. I only say whether I end a turn, whether I am a rejection, and how I describe myself in the log.
"
Class {
	#name : 'TacEvent',
	#superclass : 'Object',
	#category : 'Tactics-Core',
	#package : 'Tactics-Core'
}

{ #category : 'printing' }
TacEvent >> describeOn: aStream [
	"Write me as one line of the log."

	self subclassResponsibility
]

{ #category : 'testing' }
TacEvent >> endsTurn [
	"Whether I end the turn of the unit who acted."

	^ false
]

{ #category : 'testing' }
TacEvent >> isRejected [

	^ false
]

{ #category : 'printing' }
TacEvent >> printOn: aStream [

	self describeOn: aStream
]
