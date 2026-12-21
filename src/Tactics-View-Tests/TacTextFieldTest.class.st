"
I check TacTextField in a space, as a person types in it.
"
Class {
	#name : 'TacTextFieldTest',
	#superclass : 'BlSpaceTestCase',
	#instVars : [
		'field',
		'changes'
	],
	#category : 'Tactics-View-Tests',
	#package : 'Tactics-View-Tests'
}

{ #category : 'running' }
TacTextFieldTest >> setUp [

	super setUp.
	changes := OrderedCollection new.
	field := TacTextField text: 'Ka' width: 160 whenChangedDo: [ :aString | changes add: aString ].
	space root addChild: field.
	space settle
]

{ #category : 'helpers' }
TacTextFieldTest >> shown [

	^ field children first text asString
]

{ #category : 'tests' }
TacTextFieldTest >> testAClickGivesTheKeyboardAndTypingAddsAtTheEnd [

	self deny: field isEditing.
	field eventSimulator click.
	self assert: field isEditing.
	self assert: self shown equals: 'Ka|'.
	field eventSimulator textInput: 'ra'.
	self assert: field text equals: 'Kara'.
	self assert: self shown equals: 'Kara|'.
	self assert: changes asArray equals: #( 'Kara' )
]

{ #category : 'tests' }
TacTextFieldTest >> testBackspaceTakesOffTheLastCharacter [

	field eventSimulator click.
	3 timesRepeat: [ field eventSimulator keyPress: KeyboardKey backspace ].
	self assert: field text equals: ''.
	self assert: changes asArray equals: #( 'K' '' )
]

{ #category : 'tests' }
TacTextFieldTest >> testControlCharactersAndWhatGoesPastTheMaximumAreLeftOut [

	field maxCharacters: 4.
	field type: 'r' , String cr , String tab , 'abc'.
	self assert: field text equals: 'Kara'.
	field type: 'x'.
	self assert: field text equals: 'Kara'.
	self assert: changes asArray equals: #( 'Kara' )
]

{ #category : 'tests' }
TacTextFieldTest >> testReturnGivesBackTheKeyboard [

	field eventSimulator click.
	field eventSimulator keyPress: KeyboardKey enter.
	self deny: field isEditing.
	self deny: field hasFocus.
	self assert: self shown equals: 'Ka'.
	self assertEmpty: changes
]
