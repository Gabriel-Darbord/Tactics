"
I run the player's host in this image, in a process of its own. Everything between us goes over a socket all the same, so a game can test that its battles and its AIs' messages make the trip, without a second VM. I protect from nothing.
"
Class {
	#name : 'TacLoopbackMachine',
	#superclass : 'TacPlayerMachine',
	#instVars : [
		'process',
		'starts'
	],
	#category : 'Tactics-Remote',
	#package : 'Tactics-Remote'
}

{ #category : 'host' }
TacLoopbackMachine >> hostOn: aPort token: aString [

	TacPlayerHost connectTo: aPort token: aString
]

{ #category : 'initialization' }
TacLoopbackMachine >> initialize [

	super initialize.
	starts := 0
]

{ #category : 'host' }
TacLoopbackMachine >> startHostOn: aPort token: aString [

	starts := starts + 1.
	process := [
		           [ self hostOn: aPort token: aString ]
			           on: NetworkError
			           do: [ :error | error return ] ] forkAt: Processor activePriority named: 'Player''s host'
]

{ #category : 'accessing' }
TacLoopbackMachine >> starts [
	"How many hosts I started."

	^ starts
]

{ #category : 'host' }
TacLoopbackMachine >> stopHost [

	process ifNotNil: [ process terminate ].
	process := nil
]
