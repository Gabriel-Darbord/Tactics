"
I test that fields come back as they were written, and that bytes no TacFields wrote are refused.
"
Class {
	#name : 'TacFieldsTest',
	#superclass : 'TestCase',
	#category : 'Tactics-Tests',
	#package : 'Tactics-Tests'
}

{ #category : 'helpers' }
TacFieldsTest >> afterATrip: someObjects [

	^ self read: (TacFields bytesOf: someObjects)
]

{ #category : 'helpers' }
TacFieldsTest >> read: aByteArray [

	^ TacFields fieldsIn: aByteArray ifBroken: [ #broken ]
]

{ #category : 'tests' }
TacFieldsTest >> testALongTextIsCut [

	self assert: (self afterATrip: { (String new: 5000 withAll: $a) }) first size equals: TacFields maxTextSize
]

{ #category : 'tests' }
TacFieldsTest >> testBytesThatAreNoFieldsAreRefused [
	"An unknown mark, an integer cut short, a text said to be longer than what follows or shorter than nothing, and a text that is no UTF-8."

	| lying negative broken |
	lying := TacFields bytesOf: #( 'Ann' ).
	lying at: 2 put: 200.
	negative := TacFields bytesOf: #( 'Ann' ).
	negative from: 2 to: 9 put: 255.
	broken := TacFields bytesOf: #( 'Ann' ).
	broken at: 10 put: 255.
	{
		#[ 9 ].
		#[ 2 1 2 3 ].
		lying.
		negative.
		broken } do: [ :bytes | self assert: (self read: bytes) equals: #broken ]
]

{ #category : 'tests' }
TacFieldsTest >> testTextsIntegersAndCellsComeBack [

	| fields |
	fields := {
		          'Ann'.
		          (String with: (Character codePoint: 233) with: (Character codePoint: 8364)).
		          ''.
		          0.
		          -7.
		          SmallInteger maxVal.
		          SmallInteger minVal.
		          (3 @ -2) }.
	self assert: (self afterATrip: fields) equals: fields.
	self assertEmpty: (self afterATrip: #(  )).
	self assert: (self afterATrip: #( #apply: )) equals: #( 'apply:' )
]

{ #category : 'tests' }
TacFieldsTest >> testWhatIsNoFieldComesBackNil [

	| trip |
	trip := self afterATrip: {
			        nil.
			        1.5.
			        (1 @ 2.5).
			        (2 raisedTo: 80).
			        'x' asText.
			        Object.
			        #( 1 ) }.
	self assert: trip equals: (Array new: 7)
]
