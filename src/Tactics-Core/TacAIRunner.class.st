"
I play one turn of an AI.

The AI runs in a process of its own, below the priority of mine. It never touches the battle: the turn object the battle gives it (TacBattle>>turnFor:link:) sends requests through me, its link (see TacLink), and I handle them in my process, one by one: apply: an action, say: a remark, done when playTurn: returns, fail: when it signals an error. After an action, I reply with a new copy of the battle. Only data passes between us, so the AI can also run in another VM: see TacRemoteRunner.

I take only the actions whose class the battle names (actionClassesForAIs), and keep a copy of each, so that the AI can change nothing after sending it. My transcript of the requests lets TacReplayController play the turn again without the AI.

The turn ends when an action ends it, when the AI is done or fails, when an action is rejected, or when the AI has thought longer than my time limit. I then stop the AI's process.
"
Class {
	#name : 'TacAIRunner',
	#superclass : 'TacLink',
	#instVars : [
		'battle',
		'timeLimit',
		'requests',
		'ready',
		'events',
		'process',
		'turnIsOn',
		'remarks',
		'transcript',
		'unitName',
		'notes',
		'timeLeft'
	],
	#category : 'Tactics-Core',
	#package : 'Tactics-Core'
}

{ #category : 'instance creation' }
TacAIRunner class >> aiBlock: aBlock unit: aUnit battle: aBattle timeLimit: aDuration [
	"aBlock answers the AI. It runs in the AI's process, like the AI."

	^ self new
		  setAIBlock: aBlock
		  unitName: aUnit name
		  battle: aBattle
		  timeLimit: aDuration
]

{ #category : 'rules' }
TacAIRunner class >> debuggingTimeLimit [
	"How long a turn may last while a person steps through it in the debugger."

	^ 1 day
]

{ #category : 'rules' }
TacAIRunner class >> maxNoteSize [
	"A longer note is cut: it shows in a small tag on a cell."

	^ 12
]

{ #category : 'rules' }
TacAIRunner class >> maxNotesPerTurn [
	"The notes past this many in a turn are dropped."

	^ 100
]

{ #category : 'rules' }
TacAIRunner class >> maxRemarkSize [
	"A longer remark is cut."

	^ 200
]

{ #category : 'rules' }
TacAIRunner class >> maxRemarksPerTurn [
	"The remarks past this many in a turn are dropped."

	^ 10
]

{ #category : 'instance creation' }
TacAIRunner class >> replay: aTranscript of: aUnit in: aBattle [
	"Play the turn of aUnit again from aTranscript (see transcript), without its AI. Answer the events."

	^ (self
		   aiBlock: [ self error: 'A replay runs no AI' ]
		   unit: aUnit
		   battle: aBattle
		   timeLimit: Duration zero) replay: aTranscript
]

{ #category : 'rules' }
TacAIRunner class >> requests [
	"The messages an AI may post to me."

	^ #( #apply: #say: #note:at: #done #fail: )
]

{ #category : 'rules' }
TacAIRunner class >> showingRequests [
	"The requests by which an AI only shows what it thinks: they change nothing in the battle."

	^ #( #say: #note:at: )
]

{ #category : 'rules' }
TacAIRunner class >> textClasses [
	"The classes of the texts an AI may send: the system's own strings. Their size and characters are what they say."

	^ {
		  ByteString.
		  WideString.
		  ByteSymbol.
		  WideSymbol }
]

{ #category : 'comparing' }
TacAIRunner class >> transcript: aTranscript matches: anotherTranscript [
	"Whether both transcripts hold the same messages that act, in the same order: the same selectors, with equal arguments. What an AI only shows, its remarks and notes, does not count: an AI that shows more plays the same."

	| acting otherActing |
	acting := aTranscript reject: [ :each | self showingRequests includes: each selector ].
	otherActing := anotherTranscript reject: [ :each | self showingRequests includes: each selector ].
	acting size = otherActing size ifFalse: [ ^ false ].
	acting
		with: otherActing
		do: [ :one :other | (one selector = other selector and: [ one arguments = other arguments ]) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'private' }
TacAIRunner >> addEvents: someEvents [

	events addAll: someEvents.
	(someEvents anySatisfy: [ :each | each endsTurn ]) ifTrue: [ turnIsOn := false ]
]

{ #category : 'requests' }
TacAIRunner >> apply: anAction [
	"Apply anAction to the battle, and reply with the copy of the battle the AI may read, as it is now. A rejected action ends the turn. anAction is the game's own: copyOfRequest: made it."

	| answer |
	answer := battle apply: anAction.
	self addEvents: answer.
	(answer anySatisfy: [ :each | each isRejected ]) ifTrue: [ self endTurn ].
	self reply: (battle copyForAIOf: unitName)
]

{ #category : 'private' }
TacAIRunner >> copyOfRequest: aMessage [
	"A new message like aMessage, whose action is a new one of a class the battle takes from AIs, whose text is a new string, cut to the size its request allows, and whose cell a new point of integers. A request I do not take becomes the reason I stop the AI."

	| stop |
	stop := [ :reason | ^ Message selector: #stop: argument: reason ].
	(aMessage class == Message and: [
		 (self class requests includes: aMessage selector) and: [ aMessage arguments size = aMessage selector numArgs ] ]) ifFalse: [
		stop value: 'it sent a request the battle does not take' ].
	aMessage selector = #apply: ifTrue: [
			| action |
			action := aMessage arguments first.
			(battle actionClassesForAIs includes: action class) ifFalse: [ stop value: 'it sent an action the battle does not know' ].
			^ Message
				  selector: #apply:
				  argument: (action copyForBattleIfBroken: [ stop value: 'it sent an action the battle does not know' ]) ].
	aMessage selector = #say: ifTrue: [
			^ Message selector: #say: argument: (self
					   copyOfText: aMessage arguments first
					   upTo: self class maxRemarkSize
					   ifNotText: [ stop value: 'it said something that is not text' ]) ].
	aMessage selector = #note:at: ifTrue: [
			| text cell |
			text := self
				        copyOfText: aMessage arguments first
				        upTo: self class maxNoteSize
				        ifNotText: [ stop value: 'it noted something that is not text' ].
			cell := aMessage arguments second.
			(cell class == Point and: [ cell x class == SmallInteger and: [ cell y class == SmallInteger ] ]) ifFalse: [
				stop value: 'it noted on something that is not a cell' ].
			^ Message selector: #note:at: arguments: {
					  text.
					  (cell x @ cell y) } ].
	aMessage selector = #fail: ifTrue: [
			^ Message
				  selector: #fail:
				  argument: (self copyOfText: aMessage arguments first upTo: self class maxRemarkSize ifNotText: [ 'an error' ]) ].
	^ Message selector: aMessage selector
]

{ #category : 'private' }
TacAIRunner >> copyOfText: anObject upTo: aNumber ifNotText: aBlock [
	"A new string of the first aNumber characters of anObject, if it is a string of the system's own classes: a string class of the AI's would run its code here, in the battle's process. Otherwise the value of aBlock."

	(self class textClasses includes: anObject class) ifFalse: [ ^ aBlock value ].
	^ String withAll: (anObject first: (anObject size min: aNumber))
]

{ #category : 'initialization' }
TacAIRunner >> debugWith: aBlock [
	"Have aBlock play the AI's turn, in the AI's process, given the AI and the turn: it opens a debugger, then lets the AI play (see TacAIController class>>debugTurnOf:with:). I then wait as long as a person steps through it, but the AI is told the same thinking time as in a turn of its own, so that it plays the same turn."

	turnBlock := aBlock.
	isDebugged := true.
	timeLimit := self class debuggingTimeLimit
]

{ #category : 'requests' }
TacAIRunner >> done [
	"The AI returned from playTurn:."

	self endTurn
]

{ #category : 'private' }
TacAIRunner >> dropsRequest: aMessage [
	"Whether aMessage is a remark or a note past those a turn allows. Kept, they would make the record grow as fast as an AI posts them."

	aMessage selector = #say: ifTrue: [ ^ remarks >= self class maxRemarksPerTurn ].
	aMessage selector = #note:at: ifTrue: [ ^ notes >= self class maxNotesPerTurn ].
	^ false
]

{ #category : 'AI process' }
TacAIRunner >> endAI [
	"The turn is over: stop the AI."

	process ifNotNil: [ process end ]
]

{ #category : 'private' }
TacAIRunner >> endTurn [
	"End the turn, unless the AI's actions have."

	turnIsOn ifFalse: [ ^ self ].
	self addEvents: (battle apply: (battle endTurnOf: unitName)).
	turnIsOn := false
]

{ #category : 'requests' }
TacAIRunner >> fail: aString [
	"The AI signalled an error, which aString describes."

	self stop: 'it failed: ' , (aString isString
			 ifTrue: [ aString truncateTo: self class maxRemarkSize ]
			 ifFalse: [ 'an error' ])
]

{ #category : 'running' }
TacAIRunner >> handle: aMessage [
	"Handle a request of the AI, in my process. I take a copy of it made of the game's own objects (see copyOfRequest:), so that the AI can no longer change what my transcript keeps. A request that fails to copy stops the AI. A remark or a note past those a turn allows is dropped, and stays out of the transcript (see dropsRequest:)."

	| request |
	request := [ self copyOfRequest: aMessage ]
		           on: Error
		           do: [ Message selector: #stop: argument: 'it sent a request the battle does not take' ].
	(self dropsRequest: request) ifTrue: [ ^ self ].
	self take: request
]

{ #category : 'AI side' }
TacAIRunner >> isTurnOver [
	"Whether the battle has ended the AI's turn. The AI's process reads it."

	^ turnIsOn not
]

{ #category : 'AI process' }
TacAIRunner >> nextRequest [
	"The request of the AI I waited for."

	^ requests next
]

{ #category : 'requests' }
TacAIRunner >> note: aString at: aCell [
	"Keep aString, cut if too long, as a note of the AI on aCell. Past the notes a turn allows, the AI notes nothing more."

	notes := notes + 1.
	notes > self class maxNotesPerTurn ifTrue: [ ^ self ].
	events add: (battle noteOf: unitName at: aCell text: (aString truncateTo: self class maxNoteSize))
]

{ #category : 'AI side' }
TacAIRunner >> post: aMessage [
	"Post a request to the battle's process. This runs in the AI's process. Once the turn is over, as in the AI's ensure blocks, the request is dropped."

	turnIsOn ifFalse: [ ^ self ].
	requests nextPut: aMessage.
	ready signal
]

{ #category : 'AI process' }
TacAIRunner >> problemWithin: aNumber [
	"Wait for a request of the AI. Answer nil once there is one, or why the AI must be stopped: it thought for more than aNumber milliseconds, for instance."

	^ process problemWaitingFor: ready within: aNumber
]

{ #category : 'running' }
TacAIRunner >> replay: aTranscript [
	"Play the turn again from aTranscript, the messages it was first played with, without the AI. Answer the events."

	aTranscript do: [ :each | self take: each ].
	turnIsOn ifTrue: [ self error: ('The replay of {1}''s turn ends before the turn does' format: { unitName }) ].
	^ events asArray
]

{ #category : 'running' }
TacAIRunner >> run [
	"Play the AI's turn, and answer the events, the AI's remarks among them. Run me once. Only the time the AI thinks counts against my time limit, not the time I take to handle its requests. Once the turn is over, I stop the AI: its ensure blocks run then, and can no longer act (see TacPlayerProcess>>end)."

	timeLeft := timeLimit asMilliSeconds.
	[
		self startAI.
		[ turnIsOn ] whileTrue: [
				| start problem |
				start := Time millisecondClockValue.
				problem := self problemWithin: (timeLeft max: 0).
				timeLeft := timeLeft - (Time millisecondsSince: start).
				problem ifNil: [ self handle: self nextRequest ] ifNotNil: [ self take: (Message selector: #stop: argument: 'it ' , problem) ] ] ]
		ensure: [ self endAI ].
	^ events asArray
]

{ #category : 'requests' }
TacAIRunner >> say: aString [
	"Keep aString as a remark, cut if too long. Past the remarks a turn allows, the AI talks to no one."

	remarks := remarks + 1.
	remarks > self class maxRemarksPerTurn ifTrue: [ ^ self ].
	events add: (battle remarkOf: unitName text: (aString truncateTo: self class maxRemarkSize))
]

{ #category : 'initialization' }
TacAIRunner >> setAIBlock: aBlock unitName: aName battle: aBattle timeLimit: aDuration [

	aiBlock := aBlock.
	unitName := aName.
	battle := aBattle.
	timeLimit := aDuration.
	thinkingTime := aDuration.
	requests := SharedQueue new.
	ready := Semaphore new.
	events := OrderedCollection new.
	transcript := OrderedCollection new.
	remarks := 0.
	notes := 0.
	turnIsOn := true
]

{ #category : 'AI process' }
TacAIRunner >> startAI [
	"Have the AI play its turn, in a process of its own."

	| turn |
	turn := battle turnFor: unitName link: self.
	process := TacPlayerProcess running: [ self play: turn ] named: unitName , '''s AI'.
	process start
]

{ #category : 'private' }
TacAIRunner >> stop: aReason [

	events add: (battle stopOf: unitName reason: aReason).
	self endTurn
]

{ #category : 'running' }
TacAIRunner >> take: aMessage [
	"Send aMessage to me, and note it in my transcript: the same start and the same messages give the same events again."

	transcript add: aMessage.
	aMessage sendTo: self
]

{ #category : 'accessing' }
TacAIRunner >> timeTaken [
	"How long the AI thought in this turn, once I have run."

	^ (timeLimit asMilliSeconds - (timeLeft max: 0)) milliSeconds
]

{ #category : 'accessing' }
TacAIRunner >> transcript [
	"The messages I took during the turn, in order: requests of the AI, and my reason to stop it."

	^ transcript asArray
]
