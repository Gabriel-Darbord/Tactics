# Tactics

Tactics is a Pharo toolkit for turn-based games on a grid: battles and their
replays, AIs with a time limit, grids, ratings and tournaments, and pieces of
view. It names no game. [Skirmish](https://github.com/Gabriel-Darbord/Skirmish)
is the first one built on it.

## Install

In a [Pharo 14](https://pharo.org/download) Playground:

```smalltalk
Metacello new
	baseline: 'Tactics';
	repository: 'github://Gabriel-Darbord/Tactics:main/src';
	load.
```

`load: 'Core'` leaves out the view and Bloc, for games without a window.

## Learn more

- [Making a game](docs/making-a-game.md): the packages, and how a game plugs in.

## License

[MIT](LICENSE)
