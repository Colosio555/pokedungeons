# Pikachu Movement Prototype

Small Godot 4 prototype that demonstrates walking and running animations from the supplied sprite sheet inside the Lost Cave room background.

## Run it

1. Open `project.godot` with Godot 4.x.
2. Press **F6** or click **Run Project**.
3. Start a new adventure from the title menu and select Pikachu, Charmander, Squirtle, or Bulbasaur. Move with **WASD** or the **arrow keys**. Hold **Shift** to run; press **X** to dash; press **Space** or **J** for a melee attack. At level 5, press **K** to use the selected Pokémon's special move. Press **N** to gain one test level. Press **M** to show or hide the dungeon map. Pikachu has 100 energy: running drains 24 per second, a dash costs 25, and its ray costs 30. Energy starts regenerating 0.3 seconds after spending it and restores 48 per second. Potions are used automatically when picked up. If no revive is available, press **R** after Pikachu is defeated to restart; **Esc** closes the game.

The prototype uses a 344x244 internal viewport in a 1032x732 window, scaled by an integer factor with nearest-neighbor filtering. The cave keeps its original 344x192 play area; a new framed status panel below it shows Pikachu's health, level, XP progress, and collected item counts.

There are nine room templates in `assets/rooms/`, with exits at the top, bottom, left, and right. Before play starts, the game chooses one of 38 compatible 6x6 layouts containing exactly 20 connected rooms and alternate routes. Every visible door has a matching entry in the neighboring room, so crossing a branch always follows the same connection shown on the grid. The map is hidden during play; press **M** to open or close it. It reveals visited rooms and their neighboring rooms, but does not reveal exits from an unvisited room until Pikachu enters it. The exit room is not marked: its enemies are two levels above the player's level. Defeat every enemy to unlock a room's doors; leave the exit room after defeating its enemies to win. Older map saves are regenerated in the 20-room format while the player's Pokémon and progress are retained. Each room change plays the supplied door sound, zooms in toward the exit, switches rooms, then zooms back out from the new entrance.

The current dungeon graph and Pikachu's level, XP, health, energy, and items are saved as JSON at `user://dungeon_map.json`. This is a local prototype save and can later be replaced with the distributed database service.

The rooms have different floor details, including moss, lava cracks, ice and crystal shards, stone slabs, shadows, and mushrooms. Side exits use the supplied rocky opening, mirrored for right-side doors. To regenerate the room images from the supplied cave artwork and exit reference, run `tools/generate_rooms.ps1` from PowerShell.

Each visit also places three to six rocks or ice crystals. Their positions avoid the center spawn and every active doorway. Pikachu now moves as a `CharacterBody2D`, and each obstacle is a `StaticBody2D` with a collision shape. To rebuild the cutout obstacle sprites from the supplied references, run `tools/prepare_obstacles.ps1`.

Each new room spawns one to three Geodudes. Their level matches the selected Pokémon; each level multiplies their health by 1.2 and attack by 1.1. If the player levels up while Geodudes remain alive, those enemies level up too and keep the same proportion of their health. Their level appears above each Geodude. They patrol until the player enters a visible 110-degree cone within 96 pixels, then chase and attack at close range. The chance of extra enemies increases with player level; rooms never have more than three. The selected Pokémon starts with 100 HP and melee damage increases by 10% per level. At level 5, **K** fires Pikachu's electric ray, Charmander's fire projectile, Squirtle's falling water impact, or Bulbasaur's close-range seed bomb. Bulbasaur's bomb deals high damage and consumes all 100 energy. The lower HUD shows the active Pokémon's health, energy, level, XP progress, and item counts; the upper HUD shows the nearest Geodude's health. Starter sprites and effects come from `assets/starters/`; run `tools/prepare_starter_assets.ps1` to rebuild their transparent PNGs from the supplied source images.

Defeating Geodude always grants 25 XP. The XP needed for each next level doubles: 100, then 200, 400, 800, and so on. Each Geodude has a 20% chance to drop one item: Potion (10%), Restore All (5%), Revive (3%), or Max Revive (2%). Walk over a dropped item to collect it. Potions take effect immediately on pickup: a Potion restores up to 20 HP and Restore All restores HP to 100. A sound plays when an item or Max Revive brings Pikachu from below full health to 100 HP. Revives are kept in the inventory, which has a combined limit of five Revives and Max Revives. A regular Revive restores 50 HP and a Max Revive restores 100 HP. If Pikachu faints with one revive in inventory, it is used automatically; if more than one is available, choose the item in the death menu, placed near the bottom of the screen with transparent buttons. With no revive left, press **R** to restart. XP and remaining inventory are retained after restarting.

The supplied Waterfall Cave Mystery Dungeon track plays as looping background music. Separate supplied sound effects play on level-up, successful electric-ray use, and room transitions.

Item icons come from the supplied Potion, Restore All, Revive, and Max Revive images. Run `tools/prepare_item_sprites.ps1` to remove the image backgrounds and rebuild the transparent pixel-art icons.

## Sprite source

The supplied sprite sheet is in `assets/pikachu_sheet.png`. The scene references small atlas regions for the idle, walking, and running poses. The current crop rectangles are approximate because the original sheet combines artwork and labels; adjust `IDLE_RECT`, `WALK_RECTS`, and `RUN_RECTS` in `scripts/main.gd` if a label or neighboring pose appears in a frame.

This is a personal prototype. Check the original sprite sheet's terms and obtain the necessary rights before distributing a game that includes these Pokémon assets.
