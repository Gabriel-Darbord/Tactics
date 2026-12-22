"
I load Tactics, a toolkit for turn-based games on a grid: battles with a write barrier and an event log, AIs that run in their own process, replays, grids, ratings and tournaments, and view pieces on Bloc. I name no game.

Groups:
- Core: battles, grids, ratings, and players in other VMs. It loads no Bloc, for games without a window.
- View: buttons, text, text fields, vector art, windows, picture-in-picture and the replay bar, on Bloc.
- Tests and ViewTests: their tests.
- default: all four.

	Metacello new
		baseline: 'Tactics';
		repository: 'tonel:///path/to/Tactics/src';
		load.
"
Class {
	#name : 'BaselineOfTactics',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfTactics',
	#package : 'BaselineOfTactics'
}

{ #category : 'baselines' }
BaselineOfTactics >> baseline: spec [
	"Core is the toolkit without a window; View adds its pieces on Bloc. Nothing here names a game: games load Tactics, never the other way."

	<baseline>
	spec for: #common do: [
			spec postLoadDoIt: #stopZincLoggingToTranscript.
			spec baseline: 'Bloc' with: [ spec repository: 'github://pharo-graphics/Bloc:v3.2.0/src' ].
			spec
				package: 'Tactics-Core';
				package: 'Tactics-Grid';
				package: 'Tactics-Rating';
				package: 'Tactics-Remote' with: [ spec requires: #( 'Tactics-Core' ) ];
				package: 'Tactics-View' with: [ spec requires: #( 'Bloc' ) ];
				package: 'Tactics-Tests' with: [ spec requires: #( 'Tactics-Core' 'Tactics-Grid' 'Tactics-Rating' 'Tactics-Remote' ) ];
				package: 'Tactics-View-Tests' with: [ spec requires: #( 'Tactics-View' ) ].
			spec
				group: 'Core' with: #( 'Tactics-Core' 'Tactics-Grid' 'Tactics-Rating' 'Tactics-Remote' );
				group: 'View' with: #( 'Tactics-View' );
				group: 'Tests' with: #( 'Tactics-Tests' );
				group: 'ViewTests' with: #( 'Tactics-View-Tests' );
				group: 'default' with: #( 'Core' 'View' 'Tests' 'ViewTests' ) ]
]

{ #category : 'actions' }
BaselineOfTactics >> stopZincLoggingToTranscript [
	"Loading Bloc downloads fonts with ZnClient>>logToTranscript, which turns Zinc's logging to the Transcript on for the whole image, and never off. A headless image saved while it serves an HTTP request then dies at its next start: printing a ZnServerConnectionClosedEvent whose address is nil fails, and a headless image quits on an unhandled error."

	ZnLogEvent stopLoggingToTranscript
]
