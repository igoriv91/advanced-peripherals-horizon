# Advanced Peripherals for Horizon

A port of [Advanced Peripherals](https://github.com/IntelligenceModding/AdvancedPeripherals) by IntelligenceModding to
[Horizon](https://github.com/horizon-rust/horizon), for the computers and turtles of
[Mainframe](https://github.com/igoriv91/mainframe-horizon).

The original's authors did not make this port and do not support it. See `NOTICE` and `LICENSE` (Apache-2.0).

## What it adds

| Beside a computer | What it does |
|---|---|
| Chat Box | Hears the chat, and writes in it, to one player too, and as a toast |
| Player Detector | Who is on, where, and who comes, goes and clicks it |
| Environment Detector | Biome, light, time, weather, moon, and the entities around it |
| Geo Scanner | The blocks around it, and the ores of its chunk |
| Block Reader | What the block before it is and has |
| Energy Detector | How much energy passes, and how much may |
| Inventory Manager | Moves items between a chest and the player whose Memory Card it has |
| NBT Storage | Keeps a table |

A turtle wears the first four, a Chunk Controller, which keeps its chunk loaded, or an Automata Core:

- **Weak**: digs and uses items, collects what lies around, takes fuel from a battery.
- **End**: remembers places and goes back to them at once.
- **Husbandry**: uses items on animals, and carries one.
- **Overpowered**: any of them with a nether star: tools don't wear, but the core may break.

A weak core becomes an End core with 10 endermen, or a Husbandry core with 3 cows, 3 sheep and 3 chickens, by `feedSoul`.

The functions are the ones in the [original's documentation](https://docs.advanced-peripherals.de), under the names
`chat_box`, `player_detector`, `environment_detector`, `geo_scanner`, `block_reader`, `energy_detector`,
`inventory_manager`, `nbt_storage`, `weak_automata`, `end_automata`, `husbandry_automata` and `overpowered_...`.

## Differences from the original

- Not here: Smart Glasses, the ME and RS bridges, the colony integrator, and what needs other mods, such as radiation (B15).
- B3: where a recipe takes CC: Tweaked's wired modem, it takes Mainframe's wireless modem.
- B13: `isSunny` is daytime without rain: a guess.
- B19: a scan beyond radius 8 costs fuel, so only a turtle can make one.
- B25: no filters by `fingerprint`: the original doesn't say how it makes them.
- B37: a block's front looks at who places it: which way it turns is a guess.
- B38: a click on a formatted message never runs or suggests a command.
- B39: the names of `getConfiguration`'s values, which side of the Energy Detector takes and which gives (its back and its
  front), and what digging leaves on the ground for `collectItems` are guesses, too.
- B40: an End core only warps to a place that's loaded, in the same dimension.
- B41: an animal that's taken in leaves its riders behind.
- There is no config file: the numbers are the original's defaults.
- The Player Detector's figure was drawn anew.

## State

Made with AI help (Claude), and tried on Minecraft 26.4.1 in single player, and a little on a dedicated server with one player. It was not tried
with two players at once. `PORT.md` lists
what was checked and how. Please report bugs here, not to the original's authors.

## Building

`python -I tools/bundle.py <folder> --with-mainframe` lays both mods out for `horizon-launcher native-build <folder>`.
Rules are tested without the game: `cargo test`, with Mainframe's repository beside this one.
