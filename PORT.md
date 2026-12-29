# Port: Advanced Peripherals

- Original: Advanced Peripherals 0.7.62b, NeoForge, 1.21.1, https://github.com/IntelligenceModding/AdvancedPeripherals
- Licence: Apache-2.0 / Apache-2.0 -> publishable, with its licence and NOTICE
- Horizon pin: a397caeaceaf33013856fcc42e439022effa5edb
- Shape: native, on Mainframe 0.2
- Scope of this version: the peripherals that need no storage network, and the turtles; not Smart Glasses, the ME and RS bridges nor the colony integrator

## Behaviour

Evidence: `observed:` `data:` `docs:` `author:` `vanilla:` `assumed:`.
Status: `todo`, `coded` (written, nothing shows the game calls it), `done` (a test fires its hook, or it was played),
`adapted` (differs from the original, or may), `blocked` (Horizon lacks something), `dropped` (left out on purpose).
Proof: `rule:test_name`, `host:test_name`, `played:BUILD what was seen`. `done` needs `host:` or `played:`;
rows without `played:` are delivered as never seen in the game.

| ID | Behaviour | Evidence | Horizon home | Proof | Status |
|---|---|---|---|---|---|
| B1 | Each block is a peripheral for the computers beside it, named in snake case (`chat_box`, `geo_scanner`...) | docs: docs.advanced-peripherals.de, each page | Mainframe `PeripheralType` | played:a397cae beside a computer, found by name | done |
| B2 | Recipes, models, textures, names and loot of the blocks and items in scope | data: resources of release/1.21.1 | data files | played:a397cae every block and item loads with its picture and name; each of the 15 recipes crafted once in a Crafter | done |
| B3 | Recipes that take CC's wired modem take Mainframe's wireless modem | assumed: Mainframe has no wired modem | data files | | adapted |
| B4 | Chat box: every chat message is the event `chat` (name, message, uuid, isHidden, messageUtf8) on computers with one; a message that begins with `$` reaches no player and is hidden without its `$` | docs: docs.advanced-peripherals.de, chat_box; the `$` being cut off is assumed | `server_chat` | rule:a_dollar_hides_a_message played:a397cae a plain and a hidden message heard | done |
| B5 | Chat box: `sendMessage(message, prefix, brackets, bracketColor, range, utf8)` shows `[AP] message` to all, or to those in `range`; `&` codes are colours; brackets must be two characters | docs: docs.advanced-peripherals.de, chat_box | `PlayerRef::tell` | rule:what_is_before_a_message played:a397cae a coloured message with `<>`; too soon and wrong brackets refused | done |
| B6 | Chat box: the same to one player, and with a JSON text component | docs: docs.advanced-peripherals.de, chat_box | `text_from_json`, `PlayerRef::tell` | rule:the_page_s_own_example_is_understood played:a397cae JSON with a link, to one player | done |
| B7 | Chat box: toasts to one player, plain and JSON | docs: docs.advanced-peripherals.de, chat_box and its picture: the prefix is before the message | payload to the client, `ModToast` | played:a397cae a plain toast seen on the screen; a JSON one only accepted | done |
| B8 | Chat box: 1000 ms between messages, 1024 characters at most, any range and dimension; prefix "AP" | data: generated config `peripherals.toml`, "Default" comments | rule | rule:each_waits_for_itself_and_for_each_thing played:a397cae the wait | done |
| B9 | Player detector: `getOnlinePlayers`, `getPlayer`/`getPlayerPos` with every field of the page | docs: docs.advanced-peripherals.de, player_detector | `LevelRef::online_players`, `PlayerRef` | played:a397cae every field | done |
| B10 | Player detector: `getPlayersIn…`, `isPlayerIn…`, `isPlayersIn…` for Range, Coords and Cubic; Coords is [x1, x2), in the detector's own dimension | docs: docs.advanced-peripherals.de, player_detector | rule | rule:corners_come_in_any_order_and_the_high_one_is_out played:a397cae all nine, with the player inside and outside | done |
| B11 | Player detector: `playerClick` for a right click on the block, `playerJoin`, `playerLeave`, `playerChangedDimension` | docs: docs.advanced-peripherals.de, player_detector; which button is assumed | `use_without_item`, `player_logged_in`, `player_logged_out`, `player_changed_dimension` | played:a397cae each of the four heard, joining and leaving on a dedicated server with one player | done |
| B12 | Environment detector: biome, light, dimension, moon, time, weather, slime chunk (light: of the place above it), `listDimensions` | docs: docs.advanced-peripherals.de, environment_detector | `LevelRef`, `ChunkRef::is_slime_chunk` | rule:the_sky played:a397cae all of them, in the overworld | done |
| B13 | Environment detector: `isSunny` is neither rain nor thunder, in the daytime | assumed: the page says only "if it is sunny" | rule | rule:the_sky | adapted |
| B14 | Environment detector: `scanEntities(range)`, places relative to the block | docs: docs.advanced-peripherals.de, environment_detector | `LevelRef::entities_in` | played:a397cae items and the player | done |
| B15 | Environment detector: `getRadiation`, `getRadiationRaw` | docs: docs.advanced-peripherals.de, environment_detector (needs Mekanism) | Mekanism isn't a dependency | | dropped |
| B16 | Geo scanner: `scan(radius)`: name, tags and relative place of every block but air | docs: docs.advanced-peripherals.de, geo_scanner; relative places are assumed | `LevelRef::block_state` | played:a397cae 69 blocks in radius 2 | done |
| B17 | Geo scanner: `chunkAnalyze`: how many of each ore the chunk has | docs: docs.advanced-peripherals.de, geo_scanner | block tag `c:ores` | played:a397cae the ores of a chunk | done |
| B18 | Scans: 2000 ms between them, free to radius 8, 16 at most, 0.17 a block over the free ones, `cost(radius)` | data: generated config `peripherals.toml`, "Default" comments | rule | rule:a_scan_is_free_then_paid_then_too_far played:a397cae the wait and the price | done |
| B19 | Only a turtle can pay for a scan, from its fuel, 575 energy a point: a block scans up to the free radius | data: `enablePoweredPeripherals` is false unless changed, so blocks hold no energy; assumed: that a turtle pays the config's `energyToFuelRate` | rule | rule:a_scan_is_free_then_paid_then_too_far played:a397cae on a turtle, 9 burnt 1 fuel and 16 burnt 10, with 17222 blocks | adapted |
| B20 | Block reader: `getBlockName`, `getBlockData`, `getBlockStates`, `isTileEntity` of the block its front looks at | docs: docs.advanced-peripherals.de, block_reader | `LevelRef::block_state`, `BlockEntityRef` | played:a397cae a chest with diamonds | done |
| B21 | Energy detector: passes energy from its back to its front, up to a limit; `getTransferRate`, `get/setTransferRateLimit`; 2147483647 at most | docs: docs.advanced-peripherals.de, energy_detector; data: generated config `peripherals.toml`, "Default" comments; which side is in and out is assumed | `horizon:energy` | played:a397cae 50, 7, 0 and 100 a tick, each exact, between two creative battery boxes of Energized Power | done |
| B22 | Inventory manager: a memory card in its slot says whose inventory it reaches; right click with the card binds it to oneself | docs: docs.advanced-peripherals.de, inventory_manager, memory_card | item Part, `ModContainer` | played:a397cae bound with a click, put in by Shift-click | done |
| B23 | Inventory manager: `addItemToPlayer`, `removeItemFromPlayer(direction, filter)`; slots 0-35, 36 off hand, 100-103 armour; relative and cardinal directions; the answer is how many moved | docs: docs.advanced-peripherals.de, inventory_manager, filters | `PlayerRef::inventory_slots`, item capability | played:a397cae 5 dirt out, 3 logs by tag, 2 dirt to slot 20; every item counted | done |
| B24 | Inventory manager: `getItems`, `getArmor`, `getItemInHand`, `getItemInOffHand`, `getOwner`, `isPlayerEquipped`, `isWearing`, `getFreeSlot`, `isSpaceAvailable`, `getEmptySpace` | docs: docs.advanced-peripherals.de, inventory_manager | `PlayerRef::inventory_slots` | played:a397cae all of them | done |
| B25 | Filters by `fingerprint` | docs: docs.advanced-peripherals.de, filters: MD5 of nbt, name and display name, in an order it doesn't say | unknown order | | dropped |
| B26 | NBT storage: `read`, `writeJson`, `writeTable`, kept with the block; 1048576 bytes at most | docs: docs.advanced-peripherals.de, nbt_storage; data: generated config `peripherals.toml`, "Default" comments | block entity's saved compound | played:a397cae a table and JSON written and read, kept after reopening the world; a list and a text too long refused | done |
| B27 | Turtles wear the chat box, player detector, environment detector and geo scanner, with the same functions | docs: docs.advanced-peripherals.de, turtles | Mainframe `PeripheralType`::upgrade | played:a397cae the four of them worn and used | done |
| B28 | Chunky turtle: the chunk controller keeps the turtle's chunk loaded | docs: docs.advanced-peripherals.de, chunky_turtle | Mainframe `PeripheralType`::keeps_loaded | played:a397cae worn, and found as `chunky`; with the player 5000 blocks away a program went on without a pause, and without the controller it stood still | done |
| B29 | Weak automata: `lookAtBlock`, `lookAtEntity`, `digBlock`, `useOnBlock`, `scanItems`, `collectItems`, `collectSpecificItem` | docs: docs.advanced-peripherals.de, weak_automata | Mainframe `PeripheralType` | played:a397cae stone dug, a fence gate placed and opened, items scanned and collected | done |
| B30 | Automata: cooldowns and fuel: dig 1000 ms/1, use on block 5000/1, suck 1000/1, use on animal 2500/10, capture 50000/100, warp 1000/1 a block; rate f divides the wait and costs f + max(0, f - 2) times | data: generated config `metaphysics.toml`, "Default" comments; docs: cooldowns_and_fuel_consumption | rule | rule:a_faster_core_waits_less_and_burns_more played:a397cae waits, and 3 fuel for 3 blocks of warp | done |
| B31 | Automata: radius 2, 4, 4 and 6, and highest rate 2, 3, 3 and 4, for tier 1, tier 2, overpowered 1 and overpowered 2 | data: generated config `metaphysics.toml`, "Default" comments | rule | played:a397cae rate 9 refused, 2 kept over a restart | done |
| B32 | Weak automata: `chargeTurtle` from an item with energy, 575 a fuel point | docs: docs.advanced-peripherals.de, weak_automata; data: generated config `metaphysics.toml`, "Default" comments | `horizon:item_energy` | played:a397cae 100 points from Energized Power's creative battery | done |
| B33 | `feedSoul`: a weak core in the selected slot takes 10 endermen to be an End core, or 3 cows, 3 sheep and 3 chickens to be a Husbandry core | docs: docs.advanced-peripherals.de, end_automata, husbandry_automata | item data, `EntityRef::remove` | rule:ten_endermen_are_an_end_core rule:three_of_each_animal_are_a_husbandry_core played:a397cae 9 animals, a Husbandry core | done |
| B34 | End automata: up to 64 named points; `points`, `savePoint`, `deletePoint`, `distanceToPoint` (Manhattan), `estimateWarpCost`, `warpToPoint` | docs: docs.advanced-peripherals.de, end_automata; data: generated config `metaphysics.toml`, "Default" comments | Mainframe `PeripheralType` | rule:the_way_is_along_the_axes played:a397cae two points, 3 blocks back | done |
| B35 | Husbandry automata: `useOnAnimal`, `inspectAnimal`, `searchAnimals`, `captureAnimal`, `releaseAnimal`, `getCapturedAnimal` | docs: docs.advanced-peripherals.de, husbandry_automata | Mainframe `PeripheralType` | played:a397cae a named red sheep sheared, taken in and let out the other way | done |
| B36 | Overpowered cores do all of theirs without wearing tools, and break for good with a chance of 0.002 each time | docs: docs.advanced-peripherals.de, overpowered_automata; data: generated config `metaphysics.toml`, "Default" comments | rule | played:a397cae a pickaxe that doesn't wear; the core breaking was never seen | done |
| B37 | A block's front looks at who places it, up and down too | data: block states with `orientation`; assumed: which way it turns | `state_for_placement` | rule:a_block_looks_at_who_places_it played:a397cae two placed from the south; up and down only by the rule | adapted |
| B38 | A formatted message can open a link or copy a text, but a click never runs or suggests a command | data: the original runs them with no permission and has a list of banned ones; here they're all taken out | rule | rule:no_click_runs_a_command | adapted |
| B39 | The names in `getConfiguration`; `points` gives each point's place and dimension; what digging leaves lies on the ground; `isSunny` and the cores' peripherals in snake case | assumed: the pages don't say | Mainframe `PeripheralType` | played:a397cae | adapted |
| B40 | A warp needs its place loaded, and in the same dimension | assumed: the page says only "teleports" | Mainframe `Site::warp` | | adapted |
| B41 | An animal leaves its riders behind when it's taken in, and comes out with another UUID | assumed: so that none is ever twice | `EntityRef::nbt`, `summon` | played:a397cae a new UUID | adapted |

## Libraries

| Library | What this mod uses from it | Decision and reason |
|---|---|---|
| CC: Tweaked | computers, turtles, peripherals | Mainframe takes its place, through `computers::addon` |

## API gaps

| Rows | What is missing | Counterpart in NeoForge or Fabric | Request |
|---|---|---|---|

## Compatibility

Only builds that were checked.

| Build | `check` and `fits` | Tests | Played |
|---|---|---|---|

## Debt

| What | What goes wrong if nobody returns to it |
|---|---|
| No config file | servers can't change the numbers, as the original's can |
