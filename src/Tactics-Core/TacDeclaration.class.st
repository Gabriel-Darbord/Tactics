"
I run the methods players write to declare things, such as teams and maps: unary class-side methods that a pragma marks. A declaration runs within a time limit and its errors are caught, so that a broken one never breaks the game: the caller makes of the failure a thing that says what is wrong.
"
Class {
	#name : 'TacDeclaration',
	#superclass : 'Object',
	#category : 'Tactics-Core',
	#package : 'Tactics-Core'
}

{ #category : 'accessing' }
TacDeclaration class >> timeLimit [

	^ 1 second
]

{ #category : 'running' }
TacDeclaration class >> valueOf: aMethod ifFailed: aBlock [
	"What aMethod answers, or what aBlock answers with the reason, such as 'ran out of time', when aMethod fails or takes too much time or memory."

	^ TacPlayerProcess
		  ask: [ aMethod methodClass instanceSide perform: aMethod selector ]
		  within: self timeLimit
		  named: aMethod printString
		  ifFailed: aBlock
]

{ #category : 'running' }
TacDeclaration class >> withUniqueNames: someDeclared else: aBlock [
	"someDeclared, but each whose name another one has too is replaced by what aBlock answers for it: a name chooses a team or a map."

	^ someDeclared collect: [ :each |
			  (someDeclared count: [ :other | other name = each name ]) > 1
				  ifTrue: [ aBlock value: each ]
				  ifFalse: [ each ] ]
]
