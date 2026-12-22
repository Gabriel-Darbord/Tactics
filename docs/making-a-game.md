# Making a game

`TacRaceBattle`, in `Tactics-Tests`, is a race to ten with no board. It shows
a whole game in a few classes: start there.

## The packages

| Package | What it holds |
|---|---|
| `Tactics-Core` | `TacBattle`, with `apply:` as the only way to change a battle, its event log and its controllers. AIs run in their own process with a time limit (`TacAIRunner`) and read a copy of the battle. Replays: `TacPlayback`, `TacReplay`, `TacBranch`. |
| `Tactics-Remote` | AIs that run in a VM of their player, over a socket: `TacPlayerVM`, `TacPlayerHost`, `TacRemoteController`. |
| `Tactics-Grid` | `TacGrid`: cells, heights, neighbours, distances, lines, facings, walks, floods, and the cells seen from some cells. |
| `Tactics-Rating` | `TacRating` (Elo), `TacTournament`, `TacStanding`, `TacLadder`, `TacRatedTeam`. |
| `Tactics-View` | Bloc pieces: `TacButton`, `TacDropdown`, `TacCheckbox`, `TacTextField`, `TacText`, `TacScrollPane`, `TacVectorArt`, `TacWindow`, `TacPictureInPicture`, `TacReplayBar`, and `TacPharoWindow`, which brings Pharo's window before the game's when a tool opens there. |

`Tactics-Tests` and `Tactics-View-Tests` test them.

## How a game plugs in

- **A battle** subclasses `TacBattle`. It answers the current unit, the turn
  object an AI gets, the actions an AI may send, and the events that say an
  AI spoke or was stopped.
- **A preview** of an action, for a person about to click, is
  `aBattle foresee: anAction`: the events it would give, from a copy, so that
  the preview is what the rules do.
- **A tournament** subclasses `TacTournament` and answers a match
  (`matchOf:against:on:`). A match answers `play`; its result answers
  `outcomeFor:` and `scoreFor:`. `TacLadder` rates through its tournament.

The toolkit never names a game, and `TacToolkitTest` checks it: whatever only
one game needs stays in that game.
