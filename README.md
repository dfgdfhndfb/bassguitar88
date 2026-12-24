# Bass Guitar Apocalypse

A gameplay mod for **The Binding of Isaac: Repentance+**.

## Core items

- **Bass Guitar** — intended to become Isaac's main attack. The current prototype still modifies normal tears; a full tear/weapon replacement is not implemented yet.
- **Tuning Comic** — opens the tuning prototype and stores per-string tuning data. Interactive tuning controls are still being built.
- **Bass Amp** — releases a circular bass shockwave. Its reach and damage scale with the average and lowest string frequencies; lower tuning produces a stronger pulse. Enemies are damaged once as the expanding ring crosses them, while the game's native shockwave effect provides the outward knockback.

## Item graphics

The three collectible icons are in `gfx/items/collectibles/` and are referenced by `content/items.xml`. They are 32x32 transparent PNGs.

## Installation

1. Open the Steam installation folder for The Binding of Isaac: Repentance+.
2. Open its `mods` directory.
3. Copy this repository folder into `mods` (or clone it there).
4. Enable **Bass Guitar Apocalypse** in the in-game Mods menu.
5. Restart the game if prompted.

## Structure

- `main.lua` — mod entry point and callbacks.
- `content/items.xml` — custom collectible definitions and graphics.
- `content/itempools.xml` — item pool registration.
- `gfx/items/collectibles/` — collectible sprites.
- `scripts/` — tuning model, guitar projectile logic, and Bass Amp shockwave logic.

## Development status

This is still an early prototype. The Bass Amp's radial damage logic and first-pass item icons are now present, but the effect has not yet been tested in-game. The native shockwave visual/knockback, item pedestal rendering, and charge behavior still need a live Repentance+ test. The custom tuning UI, original animations and sounds, death-portrait art, and full Bass Guitar attack replacement are not complete.
