"
I run a player's code in a process of its own, below the priority of the process that made me, so that this one can stop it whatever the code does: it may never end, or take all the memory, as a method that calls itself for ever does in seconds.

- TacPlayerProcess ask: aBlock within: 2 seconds named: 'a coach' ifFailed: aBlockWithTheReason answers what aBlock answers. The answer is the player's object: check it, and copy the data you need out of it, before you send it anything.
- running:named: and start run code that goes on while its maker works, as an AI's turn does (TacAIRunner). problemWaitingFor:within: waits for a sign of it, and says why it must be stopped; end stops it.

The code runs in this image, among everything else: I guard against accidents, not against an attack. A process it forks goes on after I end.
"
Class {
	#name : 'TacPlayerProcess',
	#superclass : 'Object',
	#instVars : [
		'process',
		'memoryAtStart'
	],
	#category : 'Tactics-Core',
	#package : 'Tactics-Core'
}

{ #category : 'running' }
TacPlayerProcess class >> ask: aBlock within: aDuration named: aString ifFailed: aFailureBlock [
	"What aBlock, a player's code, answers in a process of its own, named aString. When it signals an error, takes longer than aDuration, takes too much memory or has its process terminated, the value of aFailureBlock, given the reason, such as 'ran out of time'."

	| answer reason ended player |
	reason := 'had its process terminated'.
	ended := Semaphore new.
	player := self
		          running: [
				          [
					          reason := [
						                    answer := aBlock value.
						                    nil ]
						                    on: self failures
						                    do: [ :error | 'failed: ' , (self descriptionOf: error) ] ] ensure: [ ended signal ] ]
		          named: aString.
	[
		player start.
		(player problemWaitingFor: ended within: aDuration asMilliSeconds) ifNotNil: [ :problem | reason := problem ] ] ensure: [
		player end ].
	^ reason ifNil: [ answer ] ifNotNil: [ aFailureBlock value: reason ]
]

{ #category : 'private' }
TacPlayerProcess class >> descriptionOf: anError [
	"Its description, in the process of the player's code: the error may be of a class of the player, whose description fails too. An UnhandledError stands for the exception that nobody handled."

	| error |
	error := anError class == UnhandledError
		         ifTrue: [ anError exception ]
		         ifFalse: [ anError ].
	^ [ (String withAll: error description asString) truncateTo: 200 ]
		  on: Error
		  do: [ 'an error' ]
]

{ #category : 'accessing' }
TacPlayerProcess class >> endingTimeLimit [
	"How long to wait for a process to end once it is stopped: its ensure blocks run then."

	^ 100 milliSeconds
]

{ #category : 'accessing' }
TacPlayerProcess class >> failures [
	"What ends a player's code: an error, and what nobody handles, such as a halt or a warning, which would open a debugger, or quit an image without a window."

	^ Error , UnhandledException
]

{ #category : 'accessing' }
TacPlayerProcess class >> memoryLimit [
	"By how many bytes the image may grow while a player's code runs."

	^ 500 * 1024 * 1024
]

{ #category : 'instance creation' }
TacPlayerProcess class >> running: aBlock named: aString [
	"A process for aBlock, a player's code, below the priority of the process that asks. It does not run yet: see start."

	^ self new setBlock: aBlock name: aString
]

{ #category : 'accessing' }
TacPlayerProcess class >> unwindingTimeLimit [
	"How long to wait for a process with a very deep stack to end. It takes about a tenth of a second."

	^ 1 second
]

{ #category : 'accessing' }
TacPlayerProcess class >> watchInterval [
	"How often to look at the memory, in milliseconds. A method that calls itself for ever takes about 1.5 MB a millisecond."

	^ 50
]

{ #category : 'running' }
TacPlayerProcess >> end [
	"Terminate my process, so that it releases what it holds, such as the Transcript's lock. Its ensure blocks run then. Terminating from the process of who asks would run them at its priority and wait for them, for ever if one of them waits for a reply. So a helper below that priority terminates it, and I wait a short while only. A process still running then is suspended.
	One that took too much memory is suspended first, so that it takes no more, and is given the time to unwind its deep stack. Its memory is then given back at once."

	| ended isTooBig limit |
	isTooBig := self usesTooMuchMemory.
	isTooBig ifTrue: [ process suspend ].
	limit := isTooBig
		         ifTrue: [ self class unwindingTimeLimit ]
		         ifFalse: [ self class endingTimeLimit ].
	ended := Semaphore new.
	[
		process terminate.
		ended signal ] forkAt: Processor activePriority - 1 named: process name , ', ending'.
	(ended waitTimeoutMilliseconds: limit asMilliSeconds) ifTrue: [ process suspend ].
	isTooBig ifTrue: [ Smalltalk garbageCollect ]
]

{ #category : 'running' }
TacPlayerProcess >> problemWaitingFor: aSemaphore within: aNumber [
	"Wait for aSemaphore, which my code signals. Answer nil once it has, or why my code must be stopped: it took more than aNumber milliseconds, or too much memory."

	| start left |
	start := Time millisecondClockValue.
	left := aNumber.
	[ aSemaphore waitTimeoutMilliseconds: ((left min: self class watchInterval) max: 0) ] whileTrue: [
			self usesTooMuchMemory ifTrue: [ ^ 'used too much memory' ].
			left := aNumber - (Time millisecondsSince: start).
			left <= 0 ifTrue: [ ^ 'ran out of time' ] ].
	^ nil
]

{ #category : 'initialization' }
TacPlayerProcess >> setBlock: aBlock name: aString [

	process := aBlock newProcess.
	process
		priority: Processor activePriority - 1;
		name: aString
]

{ #category : 'running' }
TacPlayerProcess >> start [

	memoryAtStart := Smalltalk vm memorySize.
	process resume
]

{ #category : 'testing' }
TacPlayerProcess >> usesTooMuchMemory [

	^ Smalltalk vm memorySize - memoryAtStart > self class memoryLimit
]
