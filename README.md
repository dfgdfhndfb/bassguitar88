# Bass Guitar Apocalypse

A gameplay mod for **The Binding of Isaac: Repentance+**.

## Core concept

- **Bass Guitar** — becomes Isaac's primary attack after pickup. His tear shots are converted into bass-driven projectiles.
- **Tuning Comic** — the tuning interface and per-string tuning data model. Supports alternate tunings and low tunings below standard E.
- **Bass Amp** — an active item that releases a powered bass shockwave, with strength derived from the current tuning.

## Development status

This is the first implementation scaffold. The item definitions and Lua systems are being built in stages. The custom tuning screen, original sprites, animations, sound assets, and final frequency-to-gameplay balance are not complete yet; placeholder visuals are intentional until original assets are added.

## Installation

1. Open the Steam installation folder for The Binding of Isaac: Repentance+.
2. Open its `mods` directory.
3. Copy this repository folder into `mods` (or clone it there).
4. Enable **Bass Guitar Apocalypse** in the in-game Mods menu.
5. Restart the game if prompted.

## Structure

- `main.lua` — mod entry point.
- `content/items.xml` — custom collectible definitions.
- `content/itempools.xml` — item pool registration.
- `scripts/` — tuning model, guitar weapon logic, and amp logic.

Targets the Repentance+ Lua API: https://wofsauge.github.io/IsaacDocs/rep/
