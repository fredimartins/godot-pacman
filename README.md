# ComeComeClone

A small Godot study project inspired by Pac-Man.

This repository is being used to practice core Godot 4 concepts such as scene composition, tilemaps, navigation, signals, autoloads, UI flow, audio handling, and simple mobile/web input support.

## Overview

The current project includes:

- Player movement with keyboard input and touch swipe input
- Pellet collection and score tracking
- Power-up logic with shared duration
- Ghost patrol and chase behavior
- Ghost scared state after power-ups
- Level clear and game over menus
- Web and mobile-oriented project settings

## Built With

- Godot 4.6
- GDScript

## Controls

### Desktop

- `WASD`
- Arrow keys

### Mobile / Web

- Swipe on the screen to change direction

## Project Structure

```text
assets/   Game art and audio
scenes/   Main gameplay scenes and scene scripts
scripts/  Global and UI scripts
export/   Exported web build files
```

## Main Systems

### Player

The player is implemented as a `CharacterBody2D` and handles:

- directional movement
- sprite rotation
- looping and parallel sound playback
- power-up state changes
- touch swipe input for mobile/web

### Ghost

The ghost uses `NavigationAgent2D` and waypoint-based movement. It can:

- patrol between named waypoints
- detect the player with raycasts
- chase the player
- switch to a scared state during power-ups

### Pellets and Power-Ups

- Pellets are spawned programmatically from the navigation tilemap
- A blocked area prevents pellets from appearing inside the ghost home
- Power-ups emit `power_up_used` and `power_up_end` signals
- The power-up duration is shared through the current level settings

### Game Flow

`GameManager` is configured as an autoload and controls:

- score counting
- pellet tracking
- level clear
- game over
- restart and next-level flow

## Running the Project

1. Open the project in Godot 4.6.
2. Load the project folder.
3. Run the main scene or press `F5`.

## Notes

This is a learning project, so the code favors readability and iteration over advanced architecture.

## License

This project is for study purposes.
