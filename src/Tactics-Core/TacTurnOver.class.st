"
I stop an AI whose turn is over, when it acts again. I am not an Error, so that an AI that handles errors does not keep me from stopping it.

In an AI's ensure blocks, which run after its turn while its process ends, no handler may take me: then the action is dropped, and the block goes on.
"
Class {
	#name : 'TacTurnOver',
	#superclass : 'Exception',
	#category : 'Tactics-Core',
	#package : 'Tactics-Core'
}

{ #category : 'handling' }
TacTurnOver >> defaultAction [
	"No handler takes me in an AI's ensure blocks, which run after its turn, while the AI is being stopped: the action is dropped, and the block goes on."

	^ nil
]
