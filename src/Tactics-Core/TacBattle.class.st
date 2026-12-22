"
I am the state of a turn-based game between units on a board, guarded so that only apply: changes me. A game subclasses me with its rules.

- apply: anAction is the only way to change me. It answers the events that happened, or a single TacRejected when the action is illegal and nothing changed. The action checks itself (checkIn:, which signals TacIllegalAction) and then applies itself (applyIn:). record: keeps an event in my log.
- Outside apply:, I and what lockedObjects answers are read-only: a write fails at once. A subclass adds the objects it owns to lockedObjects.
- Each unit, known by its name, has a controller: a person (TacHumanController), an AI (TacAIController) or a replay (TacReplayController). play lets the AIs play until a person's turn comes or the game ends.
- A copy of me is what an AI reads and tries actions on: it shares nothing that changes, every unit in it plays as a person, and its log starts empty.

A subclass answers currentUnit and isOver, and the hooks TacAIRunner needs: the turn object an AI gets (turnFor:link:), the action classes an AI may send (actionClassesForAIs), the action that ends a turn (endTurnOf:), and the events that say an AI spoke or was stopped (remarkOf:text:, stopOf:reason:).
"
Class {
	#name : 'TacBattle',
	#superclass : 'Object',
	#instVars : [
		'log',
		'newEvents',
		'controllers'
	],
	#category : 'Tactics-Core',
	#package : 'Tactics-Core'
}

{ #category : 'AI hooks' }
TacBattle >> actionClassesForAIs [
	"The classes of the actions an AI may send. TacAIRunner refuses any other, and copies these."

	^ self subclassResponsibility
]

{ #category : 'acting' }
TacBattle >> apply: anAction [
	"The only way to change the battle. Answer the events that happened: a single TacRejected, with its reason, when anAction is illegal and nothing changed."

	[ anAction checkIn: self ]
		on: TacIllegalAction
		do: [ :error | ^ Array with: (TacRejected action: anAction reason: error messageText) ].
	^ self unlockedDo: [
			  newEvents := OrderedCollection new.
			  anAction applyIn: self.
			  newEvents asArray ]
]

{ #category : 'controllers' }
TacBattle >> control: aName with: aController [
	"Give the unit named aName another controller, during the battle too. This changes no rule and makes no event."

	(controllers includesKey: aName) ifFalse: [ ^ self error: 'No unit is named ' , aName printString ].
	controllers at: aName put: aController
]

{ #category : 'controllers' }
TacBattle >> controllerOf: aUnit [

	^ controllers at: aUnit name
]

{ #category : 'AI hooks' }
TacBattle >> copyForAIOf: aName [
	"The copy of me that the AI of the unit named aName reads: all of me. A game with fog of war leaves out what that unit's side does not see."

	^ self copy
]

{ #category : 'accessing' }
TacBattle >> currentUnit [
	"The unit whose turn it is. It answers name."

	^ self subclassResponsibility
]

{ #category : 'AI hooks' }
TacBattle >> endTurnOf: aName [
	"The action that ends the turn of the unit named aName."

	^ self subclassResponsibility
]

{ #category : 'acting' }
TacBattle >> foresee: anAction [
	"The events apply: would answer for anAction now, for a person to see before they decide. Nothing changes in me: I apply it to a copy, so that what is foreseen is what the rules do. A game with fog of war asks the battle as the person's side sees it."

	^ self copy apply: anAction
]

{ #category : 'testing' }
TacBattle >> isAIToPlay [
	"Whether the battle goes on and an AI plays the current unit."

	^ self isOver not and: [ (self controllerOf: self currentUnit) isAutomatic ]
]

{ #category : 'testing' }
TacBattle >> isOver [

	^ self subclassResponsibility
]

{ #category : 'private' }
TacBattle >> lock [

	self lockedObjects do: [ :each | each beReadOnlyObject ]
]

{ #category : 'private' }
TacBattle >> lockedObjects [
	"What only apply: may change. A subclass adds what it owns."

	^ OrderedCollection new
		  add: self;
		  add: log;
		  yourself
]

{ #category : 'accessing' }
TacBattle >> log [
	"Every event since the start, rejections left out."

	^ log copy
]

{ #category : 'printing' }
TacBattle >> logString [
	"The log, one event per line."

	^ String streamContents: [ :stream | log do: [ :each | stream print: each ] separatedBy: [ stream cr ] ]
]

{ #category : 'AI hooks' }
TacBattle >> noteOf: aName at: aCell text: aString [
	"The event of the AI of the unit named aName noting aString on aCell, a point of integers. It stays out of the log. A game without a board shows it as a remark; a game with one draws it there."

	^ self remarkOf: aName text: aString , ' at ' , aCell printString
]

{ #category : 'acting' }
TacBattle >> play [
	"Let the AIs play until a person's turn comes or the battle ends. Answer the events, the AIs' remarks among them."

	| events |
	events := OrderedCollection new.
	[ self isAIToPlay ] whileTrue: [ events addAll: self playTurn ].
	^ events asArray
]

{ #category : 'acting' }
TacBattle >> playTurn [
	"Let the AI of the current unit play its turn, if it has one. Answer the events, the AI's remarks among them."

	| unit |
	self isAIToPlay ifFalse: [ ^ #(  ) ].
	unit := self currentUnit.
	^ (self controllerOf: unit) playTurnOf: unit in: self
]

{ #category : 'copying' }
TacBattle >> postCopy [
	"A copy is the battle as it is now, for an AI to read and to try actions on. Every unit in it plays as a person, so that its play runs no AI, and its log starts empty. A subclass copies what it owns, then locks the copy."

	super postCopy.
	self setUpLogAndControllersOf: controllers keys
]

{ #category : 'private' }
TacBattle >> record: anEvent [
	"Keep anEvent, read-only, in the log and among the events apply: answers."

	anEvent beReadOnlyObject.
	log add: anEvent.
	newEvents add: anEvent
]

{ #category : 'private' }
TacBattle >> refuse: aReason [
	"Stop checking an action: it is illegal, for aReason."

	TacIllegalAction signal: aReason
]

{ #category : 'AI hooks' }
TacBattle >> remarkOf: aName text: aString [
	"The event of the AI of the unit named aName saying aString. It stays out of the log."

	^ self subclassResponsibility
]

{ #category : 'initialization' }
TacBattle >> setUpLogAndControllersOf: someNames [
	"Start with an empty log, and a person playing each unit. The names find the controllers."

	controllers := Dictionary new.
	someNames do: [ :each | controllers at: each put: TacHumanController new ].
	log := OrderedCollection new.
	newEvents := OrderedCollection new
]

{ #category : 'AI hooks' }
TacBattle >> stopOf: aName reason: aString [
	"The event of the AI of the unit named aName being stopped for aString. It stays out of the log."

	^ self subclassResponsibility
]

{ #category : 'AI hooks' }
TacBattle >> turnFor: aName link: aRunner [
	"The object the AI of the unit named aName plays its turn through. It reads a copy of me, and sends its requests to aRunner."

	^ self subclassResponsibility
]

{ #category : 'private' }
TacBattle >> unlockedDo: aBlock [
	"Run aBlock with the battle writable, and lock it again whatever happens: what I unlocked, such as an object an event still holds, and what aBlock added."

	| unlocked |
	unlocked := self lockedObjects.
	unlocked do: [ :each | each beWritableObject ].
	^ aBlock ensure: [
			  unlocked do: [ :each | each beReadOnlyObject ].
			  self lock ]
]
