"
I check TacDropdown and its list in a space, as a person uses them with the mouse and the keyboard.
"
Class {
	#name : 'TacDropdownTest',
	#superclass : 'BlSpaceTestCase',
	#instVars : [
		'dropdown',
		'chosen'
	],
	#category : 'Tactics-View-Tests',
	#package : 'Tactics-View-Tests'
}

{ #category : 'helpers' }
TacDropdownTest >> open [

	dropdown eventSimulator click.
	space settle
]

{ #category : 'helpers' }
TacDropdownTest >> press: aKey [

	dropdown list eventSimulator keyPress: aKey.
	space settle
]

{ #category : 'running' }
TacDropdownTest >> setUp [

	super setUp.
	space extent: 400 @ 300.
	self show: #( 'one' 'two' 'three' 'four' ) chosen: 'two' at: 20 @ 20
]

{ #category : 'helpers' }
TacDropdownTest >> show: someNames chosen: aName at: aPoint [
	"Show a dropdown of someNames, instead of the one there. chosen notes each choice made."

	chosen := OrderedCollection new.
	dropdown := TacDropdown
		            choices: someNames
		            chosen: aName
		            named: [ :each | each ]
		            noted: [ :each | 'The number ' , each ]
		            whenChosenDo: [ :each | chosen add: each ].
	dropdown position: aPoint.
	space root
		removeChildren;
		addChild: dropdown.
	space settle
]

{ #category : 'helpers' }
TacDropdownTest >> shownName [

	^ dropdown children first text asString
]

{ #category : 'tests' }
TacDropdownTest >> testAClickElsewhereClosesTheListAndDoesNothingElse [

	| clicks |
	clicks := 0.
	space root addChild: ((TacButton label: 'Other' do: [ clicks := clicks + 1 ])
			 position: 300 @ 250;
			 yourself).
	self open.
	space root children second eventSimulator click.
	space settle.
	self deny: dropdown isOpen.
	self assert: clicks equals: 0.
	self assertEmpty: chosen.
	space root children second eventSimulator click.
	self assert: clicks equals: 1
]

{ #category : 'tests' }
TacDropdownTest >> testAClickOnARowChoosesItAndClosesTheList [

	self open.
	dropdown list rows third eventSimulator click.
	space settle.
	self deny: dropdown isOpen.
	self assert: self shownName equals: 'three'.
	self assert: dropdown chosen equals: 'three'.
	self assert: chosen asArray equals: #( 'three' )
]

{ #category : 'tests' }
TacDropdownTest >> testAClickOpensEveryChoiceWithItsNoteAndMarksTheOneChosen [

	| texts |
	self deny: dropdown isOpen.
	self assert: self shownName equals: 'two'.
	self open.
	self assert: dropdown isOpen.
	texts := (dropdown list allChildrenBreadthFirstSelect: [ :each | each isKindOf: BlTextElement ])
		         collect: [ :each | each text asString ]
		         as: Array.
	self assert: texts size equals: 8.
	self assertCollection: texts includesAll: #( 'one' 'four' 'The number three' ).
	self assert: dropdown list marked equals: 2.
	self assertEmpty: chosen
]

{ #category : 'tests' }
TacDropdownTest >> testAListTooLongForTheWindowScrollsToTheChoice [

	| names panel row |
	names := (1 to: 40) collect: [ :each | 'Choice ' , each printString ].
	self show: names chosen: names last at: 20 @ 20.
	self open.
	panel := dropdown list panel boundsInSpace.
	row := dropdown list rows last boundsInSpace.
	self assert: panel bottom <= 300.
	self assert: row bottom <= panel bottom.
	self assert: row top >= panel top
]

{ #category : 'tests' }
TacDropdownTest >> testAResizedWindowClosesTheList [

	self open.
	space extent: 500 @ 350.
	space settle.
	self deny: dropdown isOpen
]

{ #category : 'tests' }
TacDropdownTest >> testChoosingWhatIsChosenChangesNothing [

	self open.
	dropdown list rows second eventSimulator click.
	space settle.
	self deny: dropdown isOpen.
	self assertEmpty: chosen
]

{ #category : 'tests' }
TacDropdownTest >> testEscapeClosesTheListWithoutChoosing [

	self open.
	self press: KeyboardKey down.
	self press: KeyboardKey escape.
	self deny: dropdown isOpen.
	self assert: self shownName equals: 'two'.
	self assertEmpty: chosen
]

{ #category : 'tests' }
TacDropdownTest >> testItsWidthIsThatOfItsLongestNameWhateverIsChosen [

	| width |
	width := dropdown width.
	dropdown choose: 'three'.
	space settle.
	self assert: dropdown width equals: width.
	self show: { 'one'. 'A name far too long to show whole in a dropdown' } chosen: 'one' at: 20 @ 20.
	self assert: dropdown width < (TacDropdown maxNameWidth + 60).
	dropdown choose: dropdown choices last.
	self assert: (self shownName endsWith: '...').
	self assert: dropdown label equals: dropdown choices last
]

{ #category : 'tests' }
TacDropdownTest >> testOutOfAWindowItOpensNoListButChooses [

	dropdown removeFromParent.
	dropdown open.
	self deny: dropdown isOpen.
	dropdown choose: 'four'.
	self assert: chosen asArray equals: #( 'four' )
]

{ #category : 'tests' }
TacDropdownTest >> testTheKeyboardMovesTheMarkAndChooses [

	self open.
	self press: KeyboardKey down.
	self press: KeyboardKey down.
	self press: KeyboardKey down.
	self assert: dropdown list marked equals: 4.
	self press: KeyboardKey up.
	self press: KeyboardKey enter.
	self deny: dropdown isOpen.
	self assert: chosen asArray equals: #( 'three' )
]

{ #category : 'tests' }
TacDropdownTest >> testTheListGoesAboveADropdownNearTheBottomAndStaysInTheWindow [

	| bounds |
	self show: #( 'one' 'two' 'three' 'four' ) chosen: 'two' at: 330 @ 260.
	self open.
	bounds := dropdown list panel boundsInSpace.
	self assert: bounds bottom <= dropdown boundsInSpace top.
	self assert: bounds right <= 400.
	self assert: bounds top >= 0
]

{ #category : 'tests' }
TacDropdownTest >> testThePointerMarksTheRowUnderIt [

	self open.
	dropdown list rows fourth eventSimulator mouseMoveInside.
	self assert: dropdown list marked equals: 4
]

{ #category : 'tests' }
TacDropdownTest >> testWhatIsChosenMayBeNoneOfTheChoices [

	self show: #( 'one' 'two' ) chosen: 'gone' at: 20 @ 20.
	self assert: self shownName equals: 'gone'.
	self open.
	self press: KeyboardKey enter.
	self assert: chosen asArray equals: #( 'one' )
]
