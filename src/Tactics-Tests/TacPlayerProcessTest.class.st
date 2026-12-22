"
I test that a player's code asked a question answers in time, or gives a reason, whatever it does.
"
Class {
	#name : 'TacPlayerProcessTest',
	#superclass : 'TestCase',
	#category : 'Tactics-Tests',
	#package : 'Tactics-Tests'
}

{ #category : 'asking' }
TacPlayerProcessTest >> ask: aBlock [
	"What aBlock answers within a tenth of a second, or the reason it does not."

	^ TacPlayerProcess
		  ask: aBlock
		  within: 100 milliSeconds
		  named: 'player'
		  ifFailed: [ :reason | reason ]
]

{ #category : 'tests' }
TacPlayerProcessTest >> testAHaltOrAWarningIsAFailureAndOpensNoDebugger [

	self assert: (self ask: [ Halt now: 'look' ]) equals: 'failed: Halt: look'.
	self assert: (self ask: [ Warning signal: 'careful' ]) equals: 'failed: Warning: careful'
]

{ #category : 'tests' }
TacPlayerProcessTest >> testAnAnswerComesBackEvenNil [

	self assert: (self ask: [ 3 + 4 ]) equals: 7.
	self assert: (self ask: [ nil ]) equals: nil
]

{ #category : 'tests' }
TacPlayerProcessTest >> testAnEnsureBlockThatWaitsForEverHoldsNobody [

	| time |
	time := [ self assert: (self ask: [ [ Semaphore new wait ] ensure: [ Semaphore new wait ] ]) equals: 'ran out of time' ]
		        timeToRun.
	self assert: time < 1 second
]

{ #category : 'tests' }
TacPlayerProcessTest >> testAnErrorGivesItsReason [

	self assert: (self ask: [ self error: 'lost' ]) equals: 'failed: Error: lost'
]

{ #category : 'tests' }
TacPlayerProcessTest >> testCodeThatCallsItselfForEverIsStoppedBeforeItTakesTheMemory [

	| recurse reason size |
	size := Smalltalk vm memorySize.
	recurse := nil.
	recurse := [ :n | 1 + (recurse value: n + 1) ].
	reason := TacPlayerProcess
		          ask: [ recurse value: 1 ]
		          within: 20 seconds
		          named: 'player'
		          ifFailed: [ :why | why ].
	self assert: reason equals: 'used too much memory'.
	self assert: Smalltalk vm memorySize - size < TacPlayerProcess memoryLimit
]

{ #category : 'tests' }
TacPlayerProcessTest >> testCodeThatEndsItsOwnProcessGivesAReason [

	self assert: (self ask: [ Processor activeProcess terminate ]) equals: 'had its process terminated'
]

{ #category : 'tests' }
TacPlayerProcessTest >> testCodeThatNeverEndsIsStoppedEvenIfItCatchesEverything [

	self
		assert: (self ask: [
					 [ [ true ] whileTrue: [ [ true ] whileTrue ] ]
						 on: Exception
						 do: [ :e | e retry ] ])
		equals: 'ran out of time'
]

{ #category : 'tests' }
TacPlayerProcessTest >> testTheCodeRunsInAProcessOfItsOwnBelowMine [

	| process |
	process := self ask: [ Processor activeProcess ].
	self deny: process identicalTo: Processor activeProcess.
	self assert: process priority equals: Processor activePriority - 1.
	self assert: process isTerminated
]
