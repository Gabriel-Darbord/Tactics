"
I make the lines of text of a view, in Bloc. Every line is measured as a label, by its font's ascent and descent, so that lines of the same size have the same height and baseline. wrap:within:indent: cuts a text between words into lines that fit a width.

	TacText label: 'Hello' color: Color white.
	TacText wrap: 'A long text' within: 120 indent: 16.
"
Class {
	#name : 'TacText',
	#superclass : 'Object',
	#category : 'Tactics-View',
	#package : 'Tactics-View'
}

{ #category : 'measuring' }
TacText class >> cut: aString within: aWidth [
	"aString if it fits aWidth on one line, else as much of its start as fits before '...'."

	| low high middle |
	(self widthOf: aString) <= aWidth ifTrue: [ ^ aString ].
	low := 0.
	high := aString size - 1.
	[ low < high ] whileTrue: [
			middle := low + high + 1 // 2.
			(self widthOf: (aString first: middle) , '...') <= aWidth
				ifTrue: [ low := middle ]
				ifFalse: [ high := middle - 1 ] ].
	^ (aString first: low) trimRight , '...'
]

{ #category : 'accessing' }
TacText class >> fontSize [

	^ 13
]

{ #category : 'instance creation' }
TacText class >> label: aString color: aColor [
	"Answer a line of text, measured as a label: by its font's ascent and descent, not by its glyphs, so that every line has the same height and baseline."

	^ BlTextElement new
		  labelMeasurement;
		  text: (aString asRopedText
				   foreground: aColor;
				   fontSize: self fontSize;
				   yourself);
		  constraintsDo: [ :c | c vertical exact: self lineHeight ];
		  yourself
]

{ #category : 'accessing' }
TacText class >> lineHeight [
	"The height of a line at fontSize."

	^ 17
]

{ #category : 'measuring' }
TacText class >> widthOf: aString [
	"How wide aString is, drawn as a line, left free to be as wide as it needs."

	^ (self label: aString color: Color white)
		  measure: BlExtentMeasurementSpec unspecified;
		  measuredWidth
]

{ #category : 'measuring' }
TacText class >> wrap: aString within: aWidth indent: anIndent [
	"Cut aString between words into lines that fit aWidth, every line but the first indented by anIndent. A word too wide for a line gets one of its own."

	| lines line |
	lines := OrderedCollection new.
	line := ''.
	(aString substrings: ' ') do: [ :word |
			line isEmpty
				ifTrue: [ line := word ]
				ifFalse: [
						| longer room |
						longer := line , ' ' , word.
						room := lines isEmpty
							        ifTrue: [ aWidth ]
							        ifFalse: [ aWidth - anIndent ].
						(self widthOf: longer) <= room
							ifTrue: [ line := longer ]
							ifFalse: [
									lines add: line.
									line := word ] ] ].
	lines add: line.
	^ lines asArray
]
