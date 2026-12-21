"
I am a player of race to ten: only a name.
"
Class {
	#name : 'TacRaceUnit',
	#superclass : 'Object',
	#instVars : [
		'name'
	],
	#category : 'Tactics-Tests',
	#package : 'Tactics-Tests'
}

{ #category : 'instance creation' }
TacRaceUnit class >> named: aString [

	^ self new setName: aString
]

{ #category : 'accessing' }
TacRaceUnit >> name [

	^ name
]

{ #category : 'initialization' }
TacRaceUnit >> setName: aString [

	name := aString
]
