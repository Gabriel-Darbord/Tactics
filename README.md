# Tactics

Tactics is a Pharo toolkit for turn-based games on a grid. It holds what any
such game needs, and nothing of any one game: no fighter, spell or map.
[Skirmish](../Skirmish) is the first game built on it.

## What it holds

| Package | What it holds |
|---|---|
| `Tactics-Core` | `TacBattle`, with `apply:` as the only way to change a battle, its event log and its controllers. AIs run in their own process with a time limit (`TacAIRunner`) and read a copy of the battle. Replays: `TacPlayback`, `TacReplay`, `TacBranch`. |
| `Tactics-Remote` | AIs that run in a VM of their player, over a socket: `TacPlayerVM`, `TacPlayerHost`, `TacRemoteController`. |
| `Tactics-Grid` | `TacGrid`: cells, heights, neighbours, distances, lines, facings, walks, floods, and the cells seen from some cells. |
| `Tactics-Rating` | `TacRating` (Elo), `TacTournament`, `TacStanding`, `TacLadder`, `TacRatedTeam`. |
| `Tactics-View` | Bloc pieces: `TacButton`, `TacText`, `TacTextField`, `TacVectorArt`, `TacWindow`, `TacPictureInPicture`, `TacReplayBar`. |

`Tactics-Tests` and `Tactics-View-Tests` test them. `TacRaceBattle`, a race
to ten with no board, shows a whole game in a few classes.

## How a game plugs in

- A battle subclasses `TacBattle`. It answers the current unit, the turn
  object an AI gets, the actions an AI may send, and the events that say an
  AI spoke or was stopped.
- A tournament subclasses `TacTournament` and answers a match
  (`matchOf:against:on:`). A match answers `play`; its result answers
  `outcomeFor:` and `scoreFor:`. `TacLadder` rates through its tournament.

## Loading

	Metacello new
		baseline: 'Tactics';
		repository: 'tonel:///path/to/Tactics/src';
		load.

The `Core` group loads no Bloc, for games without a window. The `View` group
loads Bloc v3.2.0.
