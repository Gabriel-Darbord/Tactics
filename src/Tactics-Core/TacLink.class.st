"
I am what an AI's turn object talks to, in the AI's process: request: sends a message and waits for the battle's reply, a copy of the battle as it is now; post: sends one and goes on. I run the AI too, and post how it ended (play:).

Where my messages go is up to my subclasses: a TacAIRunner handles them in this image, a TacPlayerLink sends them to the arena's VM.

An AI may send these messages: apply: an action, say: a remark, note:at: a note on a cell, done when playTurn: returned, fail: when it signalled an error.
"
Class {
	#name : 'TacLink',
	#superclass : 'Object',
	#instVars : [
		'aiBlock',
		'turnBlock',
		'isDebugged',
		'thinkingTime',
		'reply',
		'replied'
	],
	#category : 'Tactics-Core',
	#package : 'Tactics-Core'
}

{ #category : 'running' }
TacLink >> endingOf: aTurn [
	"Let the AI play aTurn, and answer what to post once it is done: done, or fail: when it signals an error. A halt left in its code is a failure too, unless a person debugs the turn. aiBlock answers the AI, so that even its making runs in its process, and turnBlock has it play."

	[
		[ turnBlock value: aiBlock value value: aTurn ]
			on: TacTurnOver
			do: [ :over | ^ Message selector: #done ] ]
		on: (isDebugged
				 ifTrue: [ Error ]
				 ifFalse: [ TacPlayerProcess failures ])
		do: [ :error | ^ Message selector: #fail: argument: (TacPlayerProcess descriptionOf: error) ].
	^ Message selector: #done
]

{ #category : 'initialization' }
TacLink >> initialize [

	super initialize.
	turnBlock := [ :ai :turn | ai playTurn: turn ].
	isDebugged := false.
	replied := Semaphore new
]

{ #category : 'talking to the battle' }
TacLink >> isTurnOver [
	"Whether the battle has ended the AI's turn."

	^ self subclassResponsibility
]

{ #category : 'running' }
TacLink >> play: aTurn [
	"Run the AI, in its process. Post done when it returns, or fail: when it signals an error. When its process is terminated before, as when a person closes the debugger it stopped in, post fail: too, so that the battle does not wait for it."

	| ending |
	ending := Message selector: #fail: argument: 'its process was terminated'.
	[ ending := self endingOf: aTurn ] ensure: [ self post: ending ]
]

{ #category : 'talking to the battle' }
TacLink >> post: aMessage [
	"Send aMessage to the battle, and go on. Once the turn is over, as in the AI's ensure blocks, it is dropped."

	self subclassResponsibility
]

{ #category : 'talking to the battle' }
TacLink >> reply: aBattle [
	"Answer the request the AI waits for with aBattle, a copy for it to read. The battle's side sends me this."

	reply := aBattle.
	replied signal
]

{ #category : 'talking to the battle' }
TacLink >> request: aMessage [
	"Send aMessage to the battle and answer its reply. Once the turn is over, as in the AI's ensure blocks, the AI is stopped."

	self isTurnOver ifTrue: [ ^ TacTurnOver signal ].
	self post: aMessage.
	replied wait.
	^ reply
]

{ #category : 'accessing' }
TacLink >> thinkingTime [
	"How long the AI may think in this turn, as the turn object tells it when it starts. Under a debugger, the battle waits longer than that."

	^ thinkingTime
]
