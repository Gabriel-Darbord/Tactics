"
I test the Elo arithmetic of TacRating.
"
Class {
	#name : 'TacRatingTest',
	#superclass : 'TestCase',
	#category : 'Tactics-Tests',
	#package : 'Tactics-Tests'
}

{ #category : 'tests' }
TacRatingTest >> testAPerformanceCountsAVirtualDraw [
	"With a win against a team of 1000, and the virtual draw, a team scores 3/4 of the time: 400 log 3 points above 1000."

	self assert: (TacRating performanceFrom: #(  )) rounded equals: 1000.
	self assert: (TacRating performanceFrom: { (1000 -> 1) }) rounded equals: 1191.
	self assert: (TacRating performanceFrom: { (1000 -> 0) }) rounded equals: 809.
	self
		assert: (TacRating performanceFrom: {
					 (1200 -> 1).
					 (800 -> 0) }) rounded
		equals: 1000
]

{ #category : 'tests' }
TacRatingTest >> testTheEloModelExpectsMoreFromTheBetterTeam [

	self assert: (TacRating expectedScoreOf: 1000 against: 1000) equals: 0.5.
	self assert: (TacRating expectedScoreOf: 1400 against: 1000) closeTo: 10 / 11.
	self assert: (TacRating expectedScoreOf: 1000 against: 1400) + (TacRating expectedScoreOf: 1400 against: 1000) closeTo: 1
]
