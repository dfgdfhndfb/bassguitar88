# Bass Guitar Apocalypse

Prototype mod for The Binding of Isaac: Repentance+.

## Items
- Bass Guitar: changes fired tears into larger, stronger, piercing cyan bass shots. Damage and projectile size scale with the current bass tuning.
- Tuning Comic: unlimited-use active item. Press it to open/close the tuning screen. UP/DOWN selects one of the four strings; LEFT/RIGHT lowers or raises that string by one semitone. Frequencies and note names update immediately.
- Bass Amp: six-charge active item. Creates a custom concentric bass pulse, damages each enemy once as the ring passes, and pushes enemies outward. Lower tuning increases its reach and damage.

## Installation
Download the ZIP from GitHub and put the extracted bassguitar88 folder inside the game's mods directory. Enable the mod and restart the game.

## Files
- content/items.xml: custom item definitions and sprite paths.
- gfx/items/collectibles/: item pedestal/inventory sprites.
- gfx/effects/: custom bass pulse art and animation.
- main.lua: callbacks, tuning comic input and rendering.
- scripts/: guitar, tuning and amp logic.

## Test status
This implementation pass has not yet been launched inside the user's Repentance+ installation. The custom ANM2 pulse sprite and Lua API behaviour must be verified in-game. If an API or rendering issue appears, capture log.txt from the mod/game folder.
