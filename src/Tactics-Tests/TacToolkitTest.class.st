"
I check that the toolkit stays apart from the games built on it: no class of a Tactics package inherits from a class of a package that builds on the toolkit, and no method of one names such a class or extends one. A package builds on the toolkit when one of its classes inherits from a toolkit class or one of its methods names one. I name no game, so I hold whatever game is loaded with the toolkit.

I see only the classes a method names in its code. A method that finds a class by its name at run time, as in Smalltalk at: #SkBattle, escapes me.
"
Class {
	#name : 'TacToolkitTest',
	#superclass : 'TestCase',
	#category : 'Tactics-Tests',
	#package : 'Tactics-Tests'
}

{ #category : 'testing' }
TacToolkitTest >> buildsOnTheToolkit: aPackage [
	"Whether aPackage is outside the toolkit and uses it. Such a package is a game, or part of one, whatever its name."

	^ (self isOfTheToolkit: aPackage) not and: [
			  (aPackage definedClasses anySatisfy: [ :each | self inheritsFromTheToolkit: each ]) or: [
				  aPackage methods anySatisfy: [ :each | self namesTheToolkit: each ] ] ]
]

{ #category : 'testing' }
TacToolkitTest >> inheritsFromTheToolkit: aClass [

	^ aClass allSuperclasses anySatisfy: [ :each | self isOfTheToolkit: each package ]
]

{ #category : 'testing' }
TacToolkitTest >> isOfTheToolkit: aPackage [

	^ aPackage name = 'Tactics' or: [ aPackage name beginsWith: 'Tactics-' ]
]

{ #category : 'testing' }
TacToolkitTest >> namesTheToolkit: aMethod [

	^ aMethod referencedClasses anySatisfy: [ :each | self isOfTheToolkit: each package ]
]

{ #category : 'tests' }
TacToolkitTest >> testAClassOrAMethodBuildsOnTheToolkitWhenItSubclassesOrNamesAToolkitClass [

	self assert: (self inheritsFromTheToolkit: TacBattle newAnonymousSubclass).
	self deny: (self inheritsFromTheToolkit: Object newAnonymousSubclass).
	self assert: (self namesTheToolkit: (Object compiler compile: 'grid ^ TacGrid')).
	self deny: (self namesTheToolkit: (Object compiler compile: 'list ^ OrderedCollection'))
]

{ #category : 'tests' }
TacToolkitTest >> testTheToolkitExtendsNoClassOfAGame [

	| offenders |
	offenders := OrderedCollection new.
	self toolkitPackages do: [ :package |
			package extensionMethods do: [ :method |
				(self buildsOnTheToolkit: method methodClass instanceSide package) ifTrue: [ offenders add: method printString ] ] ].
	self assertEmpty: offenders
]

{ #category : 'tests' }
TacToolkitTest >> testTheToolkitInheritsFromNoClassOfAGame [

	| offenders |
	offenders := OrderedCollection new.
	self toolkitPackages do: [ :package |
			package definedClasses do: [ :each |
					(each allSuperclasses anySatisfy: [ :superclass | self buildsOnTheToolkit: superclass package ]) ifTrue: [
						offenders add: each name ] ] ].
	self assertEmpty: offenders
]

{ #category : 'tests' }
TacToolkitTest >> testTheToolkitNamesNoClassOfAGame [

	| offenders |
	offenders := OrderedCollection new.
	self toolkitPackages do: [ :package |
			package methods do: [ :method |
					method referencedClasses do: [ :each |
							(self buildsOnTheToolkit: each package) ifTrue: [
									offenders add: ('{1} names {2}' format: {
												 method printString.
												 each name }) ] ] ] ].
	self assertEmpty: offenders
]

{ #category : 'accessing' }
TacToolkitTest >> toolkitPackages [

	| packages |
	packages := PackageOrganizer default packages select: [ :each | self isOfTheToolkit: each ].
	self denyEmpty: packages.
	^ packages
]
