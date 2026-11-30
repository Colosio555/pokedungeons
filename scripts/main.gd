extends Node2D

const VIEW_SIZE := Vector2(344, 192)
const PLAYER_START := Vector2(172, 101)
const WALK_SPEED := 48.0
const RUN_SPEED := 78.0
const MAX_ENERGY := 100.0
const ENERGY_REGEN_PER_SECOND := 48.0
const RUN_ENERGY_PER_SECOND := 24.0
const DASH_ENERGY_COST := 25.0
const DASH_DURATION := 0.20
const DASH_SPEED := 210.0
const ELECTRIC_RAY_ENERGY_COST := 30.0
const BULBASAUR_BOMB_RADIUS := 58.5
const ENERGY_REGEN_DELAY := 0.30
const PLAYER_MAX_HEALTH := 100.0
const GEODUDE_MAX_HEALTH := 30.0
const PLAYER_ATTACK_DAMAGE := 12.0
const PLAYER_ATTACK_RANGE := 38.0
const PLAYER_ATTACK_COOLDOWN := 0.48
const GEODUDE_ATTACK_DAMAGE := 7.0
const GEODUDE_ATTACK_RANGE := 24.0
const GEODUDE_ATTACK_COOLDOWN := 1.15
const GEODUDE_VISION_RANGE := 96.0
const GEODUDE_VISION_HALF_ANGLE := 55.0
const GEODUDE_CHASE_SPEED := 22.0
const GEODUDE_PATROL_SPEED := 10.0
const EXPERIENCE_PER_GEODUDE := 25
const EXPERIENCE_PER_LEVEL := 100
const MAX_REVIVES := 5
const MAX_GEODUDES_PER_ROOM := 3
const GEODUDE_HEALTH_PER_LEVEL := 0.20
const GEODUDE_DAMAGE_PER_LEVEL := 0.10
const DUNGEON_SAVE_PATH := "user://dungeon_map.json"
const DUNGEON_MAP_VERSION := 6
const ROOM_MAP_STEP := 1
const DUNGEON_ROOM_COUNT := 20
const DUNGEON_GRID_WIDTH := 6
const DUNGEON_GRID_HEIGHT := 6
# Randomly selected connected 6x6 layouts with exactly 20 rooms. Every
# layout uses compatible door masks and contains alternate routes.
const DUNGEON_LAYOUT_MASKS: Array[int] = [
	1599468359, 1431829955, 43648545734, 1203237703, 9557767046, 1706554310,
	74956763, 17471372739, 1707075468, 1710617542, 10368119235, 8748269272,
	2390228760, 36037259715, 633336774, 1130364355, 5628097414, 1811739075,
	1170208652, 5896466883, 1170207686, 9822925766, 4512544652, 1136653254,
	1136654220, 40793600384, 10124849603, 5863436739, 1744630211, 23621919488,
	637400006, 1266545606, 4521325510, 6442312448, 11257235212, 1199436742,
	1602023875, 1333654406,
]
const LIGHTNING_RECT := Rect2i(292, 12, 28, 122)
const DOOR_CENTER_X := 172.0
const DOOR_CENTER_Y := 99.0
const ROOMS := [
	{"name": "Cueva Perdida", "path": "res://assets/rooms/cueva_base.png", "exits": ["north", "south"], "obstacles": "rock"},
	{"name": "Galería de Musgo", "path": "res://assets/rooms/cueva_musgo.png", "exits": ["north", "west"], "obstacles": "rock"},
	{"name": "Gruta de Brasa", "path": "res://assets/rooms/cueva_ember.png", "exits": ["south", "east"], "obstacles": "rock"},
	{"name": "Caverna de Hielo", "path": "res://assets/rooms/cueva_hielo.png", "exits": ["west", "east"], "obstacles": "ice"},
	{"name": "Salón Cristalino", "path": "res://assets/rooms/cueva_cristal.png", "exits": ["north", "south", "west", "east"], "obstacles": "ice"},
	{"name": "Ruinas Hundidas", "path": "res://assets/rooms/cueva_ruinas.png", "exits": ["north", "west", "east"], "obstacles": "rock"},
	{"name": "Pozo de Sombras", "path": "res://assets/rooms/cueva_sombras.png", "exits": ["south", "west"], "obstacles": "ice"},
	{"name": "Galería de Hongos", "path": "res://assets/rooms/cueva_hongos.png", "exits": ["north", "south", "east"], "obstacles": "mixed"},
	{"name": "Túnel Angosto", "path": "res://assets/rooms/tunel_angosto.png", "exits": ["north"], "obstacles": "rock"},
]

# Regions are frame rectangles in the supplied 440x789 sprite sheet.
# These select the first four frames in the Walking and Running rows.
const WALK_RECTS: Array[Rect2i] = [
	Rect2i(22, 77, 43, 39),
	Rect2i(62, 77, 43, 39),
	Rect2i(104, 77, 43, 39),
	Rect2i(145, 77, 43, 39),
]
const RUN_RECTS: Array[Rect2i] = [
	Rect2i(22, 135, 56, 43),
	Rect2i(78, 135, 66, 43),
	Rect2i(145, 135, 75, 43),
	Rect2i(215, 135, 63, 43),
]
const IDLE_RECT := Rect2i(23, 17, 42, 42)
const ATTACK_RECTS: Array[Rect2i] = [
	Rect2i(18, 502, 48, 41),
	Rect2i(65, 502, 48, 41),
	Rect2i(112, 502, 48, 41),
]
const FIRE_EFFECT_RECTS: Array[Rect2i] = [
	Rect2i(53, 532, 49, 59), Rect2i(128, 435, 60, 156),
	Rect2i(210, 366, 85, 225), Rect2i(307, 276, 80, 316),
	Rect2i(432, 246, 98, 345),
]
const WATER_EFFECT_RECTS: Array[Rect2i] = [
	Rect2i(217, 248, 81, 77), Rect2i(332, 248, 132, 127),
	Rect2i(525, 254, 90, 162), Rect2i(676, 279, 64, 118),
	Rect2i(836, 321, 64, 150),
]
const BULBASAUR_BOMB_RECTS: Array[Rect2i] = [
	Rect2i(180, 189, 77, 72), Rect2i(425, 172, 101, 100),
	Rect2i(675, 133, 174, 173), Rect2i(924, 89, 270, 258),
]

var player: CharacterBody2D
var player_sprite: AnimatedSprite2D
var world_root: Node2D
var frames: SpriteFrames
var selected_sprite_texture: Texture2D
var geodude_frames: SpriteFrames
var animation_name := "idle"
var facing_left := false
var room_sprite: Sprite2D
var obstacle_container: Node2D
var enemy_container: Node2D
var reward_container: Node2D
var rock_texture: Texture2D
var ice_texture: Texture2D
var geodudes: Array[Dictionary] = []
var player_health_label: Label
var player_health_fill: ColorRect
var energy_label: Label
var energy_fill: ColorRect
var xp_bar_fill: ColorRect
var geodude_health_label: Label
var geodude_health_fill: ColorRect
var geodude_health_background: ColorRect
var pikachu_texture: Texture2D
var charmader_texture: Texture2D
var squirtle_texture: Texture2D
var bulbasaur_texture: Texture2D
var fire_effect_frames: SpriteFrames
var water_effect_frames: SpriteFrames
var bulbasaur_bomb_frames: SpriteFrames
var game_over_label: Label
var xp_label: Label
var potion_count_label: Label
var restore_all_count_label: Label
var revive_inventory_label: Label
var max_revive_count_label: Label
var reward_label: Label
var reward_message_timer := 0.0
var revive_panel: ColorRect
var revive_prompt: Label
var revive_button: Button
var max_revive_button: Button
var background_music_player: AudioStreamPlayer
var full_health_sound_player: AudioStreamPlayer
var level_up_sound_player: AudioStreamPlayer
var room_door_sound_player: AudioStreamPlayer
var electric_sound_player: AudioStreamPlayer
var map_panel: Panel
var map_canvas: Control
var map_title: Label
var map_legend: Label
var menu_overlay: ColorRect
var menu_title: Label
var menu_subtitle: Label
var menu_start_button: Button
var menu_continue_button: Button
var menu_quit_button: Button
var starter_select_nodes: Array[Control] = []
var player_health := PLAYER_MAX_HEALTH
var experience := 0
var experience_to_next_level := EXPERIENCE_PER_LEVEL
var player_level := 1
var potions_collected := 0
var restore_all_collected := 0
var revives := 0
var max_revives := 0
var player_attack_cooldown := 0.0
var player_attack_timer := 0.0
var player_energy := MAX_ENERGY
var energy_regen_delay := 0.0
var dash_timer := 0.0
var dash_direction := Vector2.RIGHT
var last_move_direction := Vector2.RIGHT
var player_is_dead := false
var spawned_obstacle_positions: Array[Vector2] = []
var current_room_index := 0
var current_room_id := "0"
var exit_room_id := ""
var next_room_id := 1
var dungeon_rooms: Dictionary = {}
var selected_pokemon_id := "pikachu"
var saved_pokemon_id := "pikachu"
var has_saved_game := false
var game_started := false
var game_won := false
var room_transitioning := false
var map_expanded := false
var map_visible := false
var rng := RandomNumberGenerator.new()

const ROOM_TRANSITION_ZOOM := 1.55
const ROOM_TRANSITION_SECONDS := 0.22


func _ready() -> void:
	rng.randomize()
	_load_dungeon_state()
	_load_starter_assets()
	_setup_audio()
	world_root = Node2D.new()
	world_root.name = "World"
	add_child(world_root)
	_build_room()
	_build_player()
	_build_geodude_frames()
	_build_hud()
	player.position = PLAYER_START
	_setup_obstacles()
	_setup_enemy_container()
	_setup_reward_container()
	_spawn_obstacles()
	_spawn_geodude()
	_update_map_panel()
	_build_menu()


func _load_dungeon_state() -> void:
	if not FileAccess.file_exists(DUNGEON_SAVE_PATH):
		_create_new_dungeon()
		return
	var save_file := FileAccess.open(DUNGEON_SAVE_PATH, FileAccess.READ)
	if save_file == null:
		_create_new_dungeon()
		return
	var loaded_data: Variant = JSON.parse_string(save_file.get_as_text())
	if not (loaded_data is Dictionary) or not (loaded_data.get("rooms", {}) is Dictionary):
		_create_new_dungeon()
		return
	var progress: Variant = loaded_data.get("player", {})
	if int(loaded_data.get("map_version", 0)) != DUNGEON_MAP_VERSION:
		_restore_saved_player_progress(progress)
		_create_new_dungeon()
		has_saved_game = true
		saved_pokemon_id = selected_pokemon_id
		return
	var loaded_rooms: Dictionary = loaded_data.get("rooms", {})
	var saved_room_id := str(loaded_data.get("current_room_id", "0"))
	if loaded_rooms.is_empty() or not loaded_rooms.has(saved_room_id):
		_create_new_dungeon()
		return
	dungeon_rooms = loaded_rooms
	current_room_id = saved_room_id
	exit_room_id = str(loaded_data.get("exit_room_id", ""))
	next_room_id = maxi(1, int(loaded_data.get("next_room_id", dungeon_rooms.size())))
	var saved_room: Dictionary = dungeon_rooms[current_room_id]
	current_room_index = clampi(int(saved_room.get("template", 0)), 0, ROOMS.size() - 1)
	saved_room["visited"] = true
	dungeon_rooms[current_room_id] = saved_room
	_restore_saved_player_progress(progress)
	game_won = bool(loaded_data.get("completed", false))
	if not _is_dungeon_graph_valid():
		_create_new_dungeon()
		has_saved_game = true
		saved_pokemon_id = selected_pokemon_id
		return
	has_saved_game = true
	saved_pokemon_id = selected_pokemon_id


func _restore_saved_player_progress(progress: Variant) -> void:
	if not (progress is Dictionary):
		return
	selected_pokemon_id = str(progress.get("pokemon", "pikachu"))
	saved_pokemon_id = selected_pokemon_id
	player_health = clampf(float(progress.get("health", PLAYER_MAX_HEALTH)), 1.0, PLAYER_MAX_HEALTH)
	player_energy = clampf(float(progress.get("energy", MAX_ENERGY)), 0.0, MAX_ENERGY)
	player_level = maxi(1, int(progress.get("level", 1)))
	experience = maxi(0, int(progress.get("experience", 0)))
	experience_to_next_level = maxi(EXPERIENCE_PER_LEVEL, int(progress.get("experience_to_next_level", EXPERIENCE_PER_LEVEL)))
	potions_collected = maxi(0, int(progress.get("potions", 0)))
	restore_all_collected = maxi(0, int(progress.get("restore_all", 0)))
	revives = maxi(0, int(progress.get("revives", 0)))
	max_revives = maxi(0, int(progress.get("max_revives", 0)))


func _create_new_dungeon() -> void:
	dungeon_rooms.clear()
	game_won = false
	var layout_mask: int = DUNGEON_LAYOUT_MASKS[rng.randi_range(0, DUNGEON_LAYOUT_MASKS.size() - 1)]
	var room_ids_by_position: Dictionary = {}
	var room_id_counter := 0
	for cell_index in range(DUNGEON_GRID_WIDTH * DUNGEON_GRID_HEIGHT):
		if (layout_mask & (1 << cell_index)) == 0:
			continue
		var cell_x := cell_index % DUNGEON_GRID_WIDTH
		var cell_y := floori(float(cell_index) / float(DUNGEON_GRID_WIDTH))
		var position := Vector2i(cell_x, cell_y)
		var openings: Array[String] = []
		for direction in ["north", "east", "south", "west"]:
			var neighbor_position: Vector2i = position + _map_direction_step(direction)
			if neighbor_position.x < 0 or neighbor_position.x >= DUNGEON_GRID_WIDTH or neighbor_position.y < 0 or neighbor_position.y >= DUNGEON_GRID_HEIGHT:
				continue
			var neighbor_index := neighbor_position.y * DUNGEON_GRID_WIDTH + neighbor_position.x
			if (layout_mask & (1 << neighbor_index)) != 0:
				openings.append(direction)
		var template_index := _room_template_for_exits(openings)
		if template_index < 0:
			push_error("El diseño de mazmorra no coincide con una plantilla de sala")
			return
		var room_id := str(room_id_counter)
		room_id_counter += 1
		room_ids_by_position[position] = room_id
		dungeon_rooms[room_id] = {
			"template": template_index,
			"map_position": [position.x, position.y],
			"visited": false,
			"cleared": false,
			"is_exit": false,
			"connections": {},
		}

	for room_id_value in dungeon_rooms.keys():
		var room_id := str(room_id_value)
		var room: Dictionary = dungeon_rooms[room_id]
		var connections: Dictionary = {}
		var position := _room_grid_position(room)
		var template_index := int(room["template"])
		for direction in ROOMS[template_index]["exits"]:
			var target_position: Vector2i = position + _map_direction_step(direction)
			var target_room_id := str(room_ids_by_position.get(target_position, ""))
			if target_room_id.is_empty():
				push_error("La sala %s tiene una salida sin pareja en %s" % [room_id, direction])
				return
			connections[direction] = target_room_id
		room["connections"] = connections
		dungeon_rooms[room_id] = room

	var room_ids: Array[String] = []
	for room_id_value in dungeon_rooms.keys():
		room_ids.append(str(room_id_value))
	if room_ids.is_empty():
		push_error("No se pudo generar ninguna sala")
		return
	exit_room_id = room_ids[rng.randi_range(0, room_ids.size() - 1)]
	var exit_room: Dictionary = dungeon_rooms[exit_room_id]
	exit_room["is_exit"] = true
	dungeon_rooms[exit_room_id] = exit_room
	var exit_distances := _room_distances_from(exit_room_id)
	var farthest_room_ids: Array[String] = []
	var farthest_distance := -1
	for room_id in room_ids:
		var room_distance := int(exit_distances.get(room_id, -1))
		if room_distance > farthest_distance:
			farthest_distance = room_distance
			farthest_room_ids.clear()
			farthest_room_ids.append(room_id)
		elif room_distance == farthest_distance:
			farthest_room_ids.append(room_id)
	current_room_id = farthest_room_ids[rng.randi_range(0, farthest_room_ids.size() - 1)]
	var start_room: Dictionary = dungeon_rooms[current_room_id]
	start_room["visited"] = true
	dungeon_rooms[current_room_id] = start_room
	current_room_index = int(start_room["template"])
	next_room_id = dungeon_rooms.size()
	if not _is_dungeon_graph_valid():
		push_error("Se generó una mazmorra con conexiones incompatibles")


func _save_dungeon_state() -> void:
	if dungeon_rooms.is_empty() or not game_started:
		return
	var save_data := {
		"current_room_id": current_room_id,
		"exit_room_id": exit_room_id,
		"next_room_id": next_room_id,
		"map_version": DUNGEON_MAP_VERSION,
		"completed": game_won,
		"rooms": dungeon_rooms,
		"player": {
			"pokemon": selected_pokemon_id,
			"health": player_health,
			"energy": player_energy,
			"level": player_level,
			"experience": experience,
			"experience_to_next_level": experience_to_next_level,
			"potions": potions_collected,
			"restore_all": restore_all_collected,
			"revives": revives,
			"max_revives": max_revives,
		},
	}
	var save_file := FileAccess.open(DUNGEON_SAVE_PATH, FileAccess.WRITE)
	if save_file != null:
		save_file.store_string(JSON.stringify(save_data))


func _map_direction_step(direction: String) -> Vector2i:
	match direction:
		"north": return Vector2i.UP * ROOM_MAP_STEP
		"south": return Vector2i.DOWN * ROOM_MAP_STEP
		"west": return Vector2i.LEFT * ROOM_MAP_STEP
		"east": return Vector2i.RIGHT * ROOM_MAP_STEP
	return Vector2i.ZERO


func _room_grid_position(room: Dictionary) -> Vector2i:
	var saved_position: Array = room.get("map_position", [0, 0])
	if saved_position.size() < 2:
		return Vector2i(-1000, -1000)
	return Vector2i(int(saved_position[0]), int(saved_position[1]))


func _room_template_for_exits(required_exits: Array[String]) -> int:
	var compatible_templates: Array[int] = []
	for template_index in range(ROOMS.size()):
		var template_exits: Array = ROOMS[template_index]["exits"]
		if template_exits.size() != required_exits.size():
			continue
		var matches := true
		for direction in required_exits:
			if not template_exits.has(direction):
				matches = false
				break
		if matches:
			compatible_templates.append(template_index)
	if compatible_templates.is_empty():
		return -1
	return compatible_templates[rng.randi_range(0, compatible_templates.size() - 1)]


func _room_distances_from(start_room_id: String) -> Dictionary:
	var distances: Dictionary = {start_room_id: 0}
	var pending_rooms: Array[String] = [start_room_id]
	while not pending_rooms.is_empty():
		var source_room_id: String = pending_rooms.pop_front()
		if not dungeon_rooms.has(source_room_id):
			continue
		var source_room: Dictionary = dungeon_rooms[source_room_id]
		var source_connections: Dictionary = source_room.get("connections", {})
		for target_room_value in source_connections.values():
			var target_room_id := str(target_room_value)
			if distances.has(target_room_id):
				continue
			distances[target_room_id] = int(distances[source_room_id]) + 1
			pending_rooms.append(target_room_id)
	return distances


func _is_dungeon_graph_valid() -> bool:
	if dungeon_rooms.size() != DUNGEON_ROOM_COUNT or not dungeon_rooms.has(exit_room_id):
		return false
	var room_at_position: Dictionary = {}
	for room_id_value in dungeon_rooms.keys():
		var room_id := str(room_id_value)
		var room: Dictionary = dungeon_rooms[room_id]
		var template_index := int(room.get("template", -1))
		if template_index < 0 or template_index >= ROOMS.size():
			return false
		var position := _room_grid_position(room)
		if position.x < 0 or position.x >= DUNGEON_GRID_WIDTH or position.y < 0 or position.y >= DUNGEON_GRID_HEIGHT or room_at_position.has(position):
			return false
		room_at_position[position] = room_id
	var exit_room: Dictionary = dungeon_rooms[exit_room_id]
	if not bool(exit_room.get("is_exit", false)):
		return false
	var total_door_count := 0
	for room_id_value in dungeon_rooms.keys():
		var room_id := str(room_id_value)
		var room: Dictionary = dungeon_rooms[room_id]
		var position := _room_grid_position(room)
		var template_index := int(room["template"])
		var exits: Array = ROOMS[template_index]["exits"]
		var connections: Dictionary = room.get("connections", {})
		if connections.size() != exits.size():
			return false
		total_door_count += connections.size()
		for direction in ["north", "east", "south", "west"]:
			var adjacent_room_id := str(room_at_position.get(position + _map_direction_step(direction), ""))
			if adjacent_room_id.is_empty():
				if exits.has(direction) or connections.has(direction):
					return false
				continue
			if not exits.has(direction) or str(connections.get(direction, "")) != adjacent_room_id:
				return false
			var adjacent_room: Dictionary = dungeon_rooms[adjacent_room_id]
			var adjacent_template_index := int(adjacent_room.get("template", -1))
			if adjacent_template_index < 0 or adjacent_template_index >= ROOMS.size():
				return false
			var opposite := _opposite_direction(direction)
			var adjacent_exits: Array = ROOMS[adjacent_template_index]["exits"]
			var adjacent_connections: Dictionary = adjacent_room.get("connections", {})
			if not adjacent_exits.has(opposite) or str(adjacent_connections.get(opposite, "")) != room_id:
				return false
	var loop_count := int(total_door_count / 2) - dungeon_rooms.size() + 1
	return loop_count >= 1 and _room_distances_from(exit_room_id).size() == DUNGEON_ROOM_COUNT


func _load_starter_assets() -> void:
	pikachu_texture = load("res://assets/pikachu_sheet.png") as Texture2D
	charmader_texture = load("res://assets/starters/charmander_sheet.png") as Texture2D
	squirtle_texture = load("res://assets/starters/squirtle_sheet.png") as Texture2D
	bulbasaur_texture = load("res://assets/starters/bulbasaur_sheet.png") as Texture2D
	fire_effect_frames = _make_effect_frames("res://assets/starters/fire_attack.png", FIRE_EFFECT_RECTS)
	water_effect_frames = _make_effect_frames("res://assets/starters/water_attack.png", WATER_EFFECT_RECTS)
	bulbasaur_bomb_frames = _make_effect_frames("res://assets/starters/bulbasaur_bomb.png", BULBASAUR_BOMB_RECTS)


func _make_effect_frames(texture_path: String, regions: Array[Rect2i]) -> SpriteFrames:
	var texture := load(texture_path) as Texture2D
	var effect_frames := SpriteFrames.new()
	effect_frames.add_animation("effect")
	effect_frames.set_animation_speed("effect", 10.0)
	effect_frames.set_animation_loop("effect", false)
	for region in regions:
		effect_frames.add_frame("effect", _atlas_texture(texture, region))
	return effect_frames


func _physics_process(delta: float) -> void:
	if not game_started:
		return
	if game_won:
		player.velocity = Vector2.ZERO
		return
	reward_message_timer = maxf(0.0, reward_message_timer - delta)
	if reward_message_timer == 0.0 and reward_label:
		reward_label.visible = false
	if player_is_dead:
		player.velocity = Vector2.ZERO
		player.move_and_slide()
		return
	if room_transitioning:
		player.velocity = Vector2.ZERO
		return
	if map_visible:
		player.velocity = Vector2.ZERO
		return
	player_attack_cooldown = maxf(0.0, player_attack_cooldown - delta)
	player_attack_timer = maxf(0.0, player_attack_timer - delta)
	if player_attack_timer == 0.0 and animation_name == "attack":
		animation_name = "idle"
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if direction.length_squared() > 0.0:
		last_move_direction = direction.normalized()
	energy_regen_delay = maxf(0.0, energy_regen_delay - delta)
	var sprint_input := Input.is_action_pressed("sprint") and direction.length_squared() > 0.0
	if energy_regen_delay == 0.0 and not sprint_input and dash_timer <= 0.0:
		player_energy = minf(MAX_ENERGY, player_energy + ENERGY_REGEN_PER_SECOND * delta)
	if Input.is_action_just_pressed("dash"):
		_try_dash()
	if Input.is_action_just_pressed("attack"):
		_try_player_attack()
	if Input.is_action_just_pressed("electric_attack"):
		_try_special_attack()

	var sprinting := sprint_input and player_energy > 0.0 and dash_timer <= 0.0
	if sprinting:
		player_energy = maxf(0.0, player_energy - RUN_ENERGY_PER_SECOND * delta)
		energy_regen_delay = ENERGY_REGEN_DELAY
	if dash_timer > 0.0:
		player.velocity = dash_direction * DASH_SPEED
		dash_timer = maxf(0.0, dash_timer - delta)
	else:
		var speed := RUN_SPEED if sprinting else WALK_SPEED
		player.velocity = direction * speed
	player.move_and_slide()
	var current_room: Dictionary = dungeon_rooms.get(current_room_id, {})
	var current_connections: Dictionary = current_room.get("connections", {})
	var exits: Array = current_connections.keys()
	var near_side_door := absf(player.position.y - DOOR_CENTER_Y) <= 12.0
	var min_x := 40.0
	var max_x := VIEW_SIZE.x - 40.0
	if near_side_door and exits.has("west"):
		min_x = -12.0
	if near_side_door and exits.has("east"):
		max_x = VIEW_SIZE.x + 12.0
	player.position.x = clampf(player.position.x, min_x, max_x)
	if near_side_door and exits.has("west") and player.position.x <= 28.0:
		_change_room("west")
		return
	if near_side_door and exits.has("east") and player.position.x >= VIEW_SIZE.x - 28.0:
		_change_room("east")
		return

	var near_vertical_door := absf(player.position.x - DOOR_CENTER_X) <= 9.0
	var min_y := 43.0
	var max_y := VIEW_SIZE.y - 41.0
	if near_vertical_door and exits.has("north"):
		min_y = 14.0
	if near_vertical_door and exits.has("south"):
		max_y = VIEW_SIZE.y - 11.0
	player.position.y = clampf(player.position.y, min_y, max_y)
	if near_vertical_door and exits.has("north") and player.position.y <= 25.0:
		_change_room("north")
		return
	if near_vertical_door and exits.has("south") and player.position.y >= 164.0:
		_change_room("south")
		return

	if direction.x < -0.1:
		facing_left = true
	elif direction.x > 0.1:
		facing_left = false
	_update_player_facing()

	if animation_name != "attack":
		var next_animation := "run" if sprinting or dash_timer > 0.0 else "walk" if direction.length_squared() > 0.0 else "idle"
		if next_animation != animation_name:
			animation_name = next_animation
			player_sprite.play(animation_name)
	_update_energy_hud()
	_update_geodude(delta)


func _build_player() -> void:
	selected_sprite_texture = _starter_texture(selected_pokemon_id)
	if selected_sprite_texture == null:
		push_error("No se encontró el sprite del Pokémon elegido")
		return

	frames = SpriteFrames.new()
	frames.add_animation("idle")
	frames.add_animation("walk")
	frames.add_animation("run")
	frames.add_animation("attack")
	frames.set_animation_speed("walk", 8.0)
	frames.set_animation_speed("run", 11.0)
	frames.set_animation_speed("attack", 9.0)
	frames.set_animation_loop("walk", true)
	frames.set_animation_loop("run", true)
	frames.set_animation_loop("idle", true)
	frames.set_animation_loop("attack", false)
	for frame_rect in _starter_frame_regions("idle"):
		_add_atlas_frame(selected_sprite_texture, frame_rect, "idle")
	for frame_rect in _starter_frame_regions("walk"):
		_add_atlas_frame(selected_sprite_texture, frame_rect, "walk")
	for frame_rect in _starter_frame_regions("run"):
		_add_atlas_frame(selected_sprite_texture, frame_rect, "run")
	for frame_rect in _starter_frame_regions("attack"):
		_add_atlas_frame(selected_sprite_texture, frame_rect, "attack")

	player = CharacterBody2D.new()
	player.name = _starter_name(selected_pokemon_id)
	player.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	player.collision_layer = 1
	player.collision_mask = 3
	var player_collision := CollisionShape2D.new()
	var player_shape := CircleShape2D.new()
	player_shape.radius = 7.5
	player_collision.shape = player_shape
	player.add_child(player_collision)

	player_sprite = AnimatedSprite2D.new()
	player_sprite.sprite_frames = frames
	player_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var starter_scale := 0.7
	if selected_pokemon_id == "bulbasaur":
		starter_scale = 0.9
	elif selected_pokemon_id == "squirtle":
		starter_scale = 0.76
	player_sprite.scale = Vector2.ONE * starter_scale
	player_sprite.z_index = 2
	player.add_child(player_sprite)
	player_sprite.animation = "idle"
	player_sprite.play()
	world_root.add_child(player)


func _starter_name(pokemon_id: String) -> String:
	match pokemon_id:
		"charmander": return "Charmander"
		"squirtle": return "Squirtle"
		"bulbasaur": return "Bulbasaur"
	return "Pikachu"


func _starter_texture(pokemon_id: String) -> Texture2D:
	match pokemon_id:
		"charmander": return charmader_texture
		"squirtle": return squirtle_texture
		"bulbasaur": return bulbasaur_texture
	return pikachu_texture


func _starter_frame_regions(animation: String) -> Array[Rect2i]:
	if selected_pokemon_id == "charmander":
		match animation:
			"idle": return [Rect2i(11, 5, 43, 41)]
			"walk": return [Rect2i(11, 151, 43, 42), Rect2i(64, 151, 42, 42), Rect2i(113, 153, 45, 40), Rect2i(167, 153, 47, 40)]
			"run": return [Rect2i(7, 108, 44, 36), Rect2i(57, 110, 44, 34), Rect2i(109, 108, 46, 33), Rect2i(164, 111, 43, 32)]
			"attack": return [Rect2i(11, 200, 43, 42), Rect2i(62, 201, 45, 41), Rect2i(118, 200, 41, 42)]
	elif selected_pokemon_id == "squirtle":
		match animation:
			"idle": return [Rect2i(7, 2, 41, 38)]
			"walk": return [Rect2i(2, 159, 41, 38), Rect2i(49, 159, 36, 38), Rect2i(89, 159, 35, 36), Rect2i(129, 159, 34, 34)]
			"run": return [Rect2i(2, 93, 44, 35), Rect2i(49, 92, 46, 34), Rect2i(98, 94, 43, 33), Rect2i(143, 93, 44, 34)]
			"attack": return [Rect2i(2, 203, 41, 38), Rect2i(52, 203, 37, 38), Rect2i(92, 203, 35, 38)]
	elif selected_pokemon_id == "bulbasaur":
		match animation:
			"idle": return [Rect2i(1, 1, 34, 31)]
			"walk": return [Rect2i(1, 95, 34, 31), Rect2i(36, 95, 35, 31)]
			"run": return [Rect2i(1, 63, 36, 31), Rect2i(38, 62, 34, 30), Rect2i(74, 61, 34, 33), Rect2i(109, 63, 34, 31)]
			"attack": return [Rect2i(0, 128, 34, 30), Rect2i(35, 127, 34, 31), Rect2i(70, 127, 34, 31), Rect2i(105, 128, 36, 30)]
	match animation:
		"idle": return [IDLE_RECT]
		"walk": return WALK_RECTS
		"run": return RUN_RECTS
		"attack": return ATTACK_RECTS
	return []


func _setup_audio() -> void:
	background_music_player = AudioStreamPlayer.new()
	background_music_player.name = "BackgroundMusic"
	var music_stream := load("res://Waterfall Cave Pokémon Mystery Dungeon Explorers of Sky Extended OST.mp3") as AudioStreamMP3
	if music_stream != null:
		music_stream.loop = true
		background_music_player.stream = music_stream
		background_music_player.volume_db = -10.0
		add_child(background_music_player)
		background_music_player.play()

	full_health_sound_player = _make_audio_player("res://healt 100 porcent.mp3", -2.0, "FullHealthSound")
	level_up_sound_player = _make_audio_player("res://Pokemon Level Up - Sound Effect (HD).mp3", -2.0, "LevelUpSound")
	room_door_sound_player = _make_audio_player("res://POKEOM DOOR SOUND EFFECT.mp3", -2.0, "RoomDoorSound")
	electric_sound_player = _make_audio_player("res://Electric SHOCK.mp3", -2.0, "ElectricRaySound")


func _make_audio_player(stream_path: String, volume_db: float, player_name: String) -> AudioStreamPlayer:
	var audio_player := AudioStreamPlayer.new()
	audio_player.name = player_name
	audio_player.stream = load(stream_path) as AudioStream
	audio_player.volume_db = volume_db
	add_child(audio_player)
	return audio_player


func _build_geodude_frames() -> void:
	var texture := load("res://assets/enemies/geodude_clean.png") as Texture2D
	if texture == null:
		push_error("No se encontró assets/enemies/geodude_clean.png")
		return
	geodude_frames = SpriteFrames.new()
	geodude_frames.add_animation("idle")
	geodude_frames.add_animation("attack")
	geodude_frames.set_animation_speed("idle", 6.0)
	geodude_frames.set_animation_speed("attack", 10.0)
	geodude_frames.set_animation_loop("idle", true)
	geodude_frames.set_animation_loop("attack", false)
	for frame_index in range(8):
		var idle_region := Rect2i(12 + frame_index * 73, 0, 62, 52)
		geodude_frames.add_frame("idle", _atlas_texture(texture, idle_region))
	for frame_index in range(8, 12):
		var attack_region := Rect2i(12 + frame_index * 73, 0, 62, 52)
		geodude_frames.add_frame("attack", _atlas_texture(texture, attack_region))


func _atlas_texture(texture: Texture2D, region: Rect2i) -> AtlasTexture:
	var atlas := AtlasTexture.new()
	atlas.atlas = texture
	atlas.region = Rect2(region.position, region.size)
	return atlas


func _add_atlas_frame(texture: Texture2D, region: Rect2i, animation: String) -> void:
	frames.add_frame(animation, _atlas_texture(texture, region))


func _build_hud() -> void:
	var status_panel := Panel.new()
	status_panel.position = Vector2(0, 192)
	status_panel.size = Vector2(VIEW_SIZE.x, 52)
	status_panel.z_index = 8
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.07, 0.15, 0.20, 0.98)
	panel_style.border_color = Color(0.93, 0.78, 0.39, 1.0)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(5)
	status_panel.add_theme_stylebox_override("panel", panel_style)
	add_child(status_panel)
	player_health_label = _make_hud_label(Vector2(8, 195), "VIDA 100/100")
	geodude_health_label = _make_hud_label(Vector2(230, 3), "GEODUDE")
	player_health_fill = _make_health_bar(Vector2(70, 197), Color(0.28, 0.83, 0.39))
	geodude_health_fill = _make_health_bar(Vector2(230, 16), Color(0.91, 0.31, 0.26), true)
	xp_bar_fill = _make_xp_bar(Vector2(183, 207))
	energy_label = _make_hud_label(Vector2(8, 207), "ENE 100")
	energy_fill = _make_energy_bar(Vector2(70, 207))
	game_over_label = _make_hud_label(Vector2(67, 211), "PIKACHU DEBILITADO - R PARA REINTENTAR")
	game_over_label.size = Vector2(260, 18)
	game_over_label.add_theme_font_size_override("font_size", 9)
	game_over_label.visible = false
	xp_label = _make_hud_label(Vector2(183, 195), "NIV. 1   XP 0/100")
	_make_hud_icon("res://assets/items/potion.png", Vector2(8, 221), Vector2(16, 16))
	potion_count_label = _make_hud_label(Vector2(27, 222), "P:0")
	_make_hud_icon("res://assets/items/restore_all.png", Vector2(81, 221), Vector2(16, 16))
	restore_all_count_label = _make_hud_label(Vector2(100, 222), "RA:0")
	_make_hud_icon("res://assets/items/revive.png", Vector2(166, 221), Vector2(16, 16))
	revive_inventory_label = _make_hud_label(Vector2(185, 222), "R:0")
	_make_hud_icon("res://assets/items/max_revive.png", Vector2(250, 221), Vector2(16, 16))
	max_revive_count_label = _make_hud_label(Vector2(269, 222), "MR:0")
	reward_label = _make_hud_label(Vector2(111, 25), "")
	reward_label.visible = false
	_build_revive_panel()
	_build_map_panel()
	_update_health_bars()
	_update_inventory_hud()


func _build_map_panel() -> void:
	map_panel = Panel.new()
	map_panel.name = "DungeonMap"
	map_panel.z_index = 30
	map_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.035, 0.055, 0.075, 0.91)
	panel_style.border_color = Color(0.72, 0.75, 0.67, 0.95)
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(3)
	map_panel.add_theme_stylebox_override("panel", panel_style)
	add_child(map_panel)

	map_title = Label.new()
	map_title.position = Vector2(5, 2)
	map_title.add_theme_font_size_override("font_size", 8)
	map_title.add_theme_color_override("font_color", Color(0.95, 0.9, 0.7))
	map_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_panel.add_child(map_title)

	map_canvas = Control.new()
	map_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_panel.add_child(map_canvas)

	map_legend = Label.new()
	map_legend.text = "P ACTUAL  ·  VERDE LIMPIA  ·  GRIS SIN EXPLORAR"
	map_legend.add_theme_font_size_override("font_size", 7)
	map_legend.add_theme_color_override("font_color", Color(0.82, 0.84, 0.78))
	map_legend.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_panel.add_child(map_legend)
	_update_map_panel()


func _update_map_panel() -> void:
	if map_panel == null or map_canvas == null:
		return
	if map_visible:
		map_panel.position = Vector2(8, 8)
		map_panel.size = Vector2(328, 176)
		map_title.position = Vector2(7, 3)
		map_title.size = Vector2(312, 15)
		map_canvas.position = Vector2(9, 22)
		map_canvas.size = Vector2(310, 130)
		map_legend.position = Vector2(8, 155)
		map_legend.size = Vector2(310, 13)
		map_legend.visible = true
	else:
		map_panel.position = Vector2(8, 8)
		map_panel.size = Vector2(112, 78)
		map_title.position = Vector2(5, 2)
		map_title.size = Vector2(102, 13)
		map_canvas.position = Vector2(5, 16)
		map_canvas.size = Vector2(102, 56)
		map_legend.visible = false
	map_panel.visible = map_visible and game_started
	var visited_count := 0
	var revealed_room_ids: Dictionary = {}
	var revealed_connections: Array[Dictionary] = []
	var revealed_edge_keys: Dictionary = {}
	for room_id_value in dungeon_rooms.keys():
		var room_id := str(room_id_value)
		var room: Dictionary = dungeon_rooms[room_id]
		if not bool(room.get("visited", false)):
			continue
		visited_count += 1
		revealed_room_ids[room_id] = true
		var connections: Dictionary = room.get("connections", {})
		for target_value in connections.values():
			var target_room_id := str(target_value)
			if not dungeon_rooms.has(target_room_id):
				continue
			revealed_room_ids[target_room_id] = true
			var first_room_id := room_id if int(room_id) < int(target_room_id) else target_room_id
			var second_room_id := target_room_id if first_room_id == room_id else room_id
			var edge_key := "%s:%s" % [first_room_id, second_room_id]
			if revealed_edge_keys.has(edge_key):
				continue
			revealed_edge_keys[edge_key] = true
			revealed_connections.append({"from": room_id, "to": target_room_id})
	map_title.text = "MAPA [M] %d/%d" % [visited_count, DUNGEON_ROOM_COUNT]
	for child in map_canvas.get_children():
		child.queue_free()
	if revealed_room_ids.is_empty():
		return

	var grid_center := Vector2((DUNGEON_GRID_WIDTH - 1) * 0.5, (DUNGEON_GRID_HEIGHT - 1) * 0.5)
	var grid_width := float(DUNGEON_GRID_WIDTH - 1)
	var grid_height := float(DUNGEON_GRID_HEIGHT - 1)
	var fit_x := maxf(1.0, map_canvas.size.x - 22.0) / grid_width
	var fit_y := maxf(1.0, map_canvas.size.y - 20.0) / grid_height
	var map_scale := minf(fit_x, fit_y)
	var screen_positions: Dictionary = {}
	for position_room_value in revealed_room_ids.keys():
		var position_room_id := str(position_room_value)
		var position_room: Dictionary = dungeon_rooms[position_room_id]
		var position_grid := Vector2(_room_grid_position(position_room))
		screen_positions[position_room_id] = map_canvas.size * 0.5 + (position_grid - grid_center) * map_scale

	for edge in revealed_connections:
		var corridor_start: Vector2 = screen_positions[str(edge["from"])]
		var corridor_end: Vector2 = screen_positions[str(edge["to"])]
		var grid_delta := corridor_end - corridor_start
		if not is_zero_approx(grid_delta.x) and not is_zero_approx(grid_delta.y):
			continue
		var corridor := Line2D.new()
		corridor.points = PackedVector2Array([corridor_start, corridor_end])
		corridor.width = 2.0 if map_expanded else 1.5
		corridor.default_color = Color(0.63, 0.70, 0.67, 0.95)
		map_canvas.add_child(corridor)

	for node_room_value in revealed_room_ids.keys():
		var node_room_id := str(node_room_value)
		var node_room: Dictionary = dungeon_rooms[node_room_id]
		var node_size := Vector2(clampf(map_scale * 0.62, 8.0, 24.0), clampf(map_scale * 0.56, 7.0, 20.0))
		var room_node := Panel.new()
		room_node.position = screen_positions[node_room_id] - node_size * 0.5
		room_node.size = node_size
		room_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var node_style := StyleBoxFlat.new()
		if node_room_id == current_room_id:
			node_style.bg_color = Color(0.95, 0.76, 0.26, 1.0)
			node_style.border_color = Color(1.0, 0.94, 0.69, 1.0)
		elif bool(node_room.get("visited", false)) and bool(node_room.get("cleared", false)):
			node_style.bg_color = Color(0.27, 0.64, 0.48, 1.0)
			node_style.border_color = Color(0.59, 0.85, 0.67, 1.0)
		elif bool(node_room.get("visited", false)):
			node_style.bg_color = Color(0.79, 0.82, 0.74, 1.0)
			node_style.border_color = Color(0.96, 0.96, 0.88, 1.0)
		else:
			node_style.bg_color = Color(0.27, 0.33, 0.36, 1.0)
			node_style.border_color = Color(0.55, 0.61, 0.60, 1.0)
		node_style.set_border_width_all(1)
		room_node.add_theme_stylebox_override("panel", node_style)
		map_canvas.add_child(room_node)
		if map_expanded and node_size.x >= 9.0 and (bool(node_room.get("visited", false)) or node_room_id == current_room_id):
			var node_label := Label.new()
			node_label.text = "P" if node_room_id == current_room_id else str(int(node_room_id) + 1)
			node_label.size = node_size
			node_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			node_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			node_label.add_theme_font_size_override("font_size", 6)
			node_label.add_theme_color_override("font_color", Color(0.08, 0.10, 0.11))
			node_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			room_node.add_child(node_label)


func _build_menu() -> void:
	menu_overlay = ColorRect.new()
	menu_overlay.name = "StartMenu"
	menu_overlay.position = Vector2.ZERO
	menu_overlay.size = Vector2(344, 244)
	menu_overlay.color = Color(0.025, 0.045, 0.065, 0.97)
	menu_overlay.z_index = 100
	add_child(menu_overlay)

	menu_title = _make_menu_label(Vector2(18, 13), "POKÉDUNGEON", 18, Color(1.0, 0.83, 0.28))
	menu_title.size = Vector2(308, 24)
	menu_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu_subtitle = _make_menu_label(Vector2(22, 41), "Elige a tu Pokémon inicial", 9, Color(0.88, 0.90, 0.84))
	menu_subtitle.size = Vector2(300, 15)
	menu_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var starter_ids := ["pikachu", "charmander", "squirtle", "bulbasaur"]
	var starter_names := ["Pikachu", "Charmander", "Squirtle", "Bulbasaur"]
	for index in range(starter_ids.size()):
		var button := Button.new()
		button.position = Vector2(13 + index * 80, 67)
		button.size = Vector2(76, 47)
		button.text = ""
		button.add_theme_color_override("font_color", Color(0.93, 0.93, 0.83))
		button.add_theme_color_override("font_hover_color", Color(1.0, 0.85, 0.34))
		button.pressed.connect(_select_starter.bind(starter_ids[index]))
		menu_overlay.add_child(button)
		var preview := TextureRect.new()
		preview.texture = _atlas_texture(_starter_texture(starter_ids[index]), _starter_preview_region(starter_ids[index]))
		preview.position = Vector2(26, 1)
		preview.size = Vector2(24, 24)
		preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(preview)
		var starter_label := Label.new()
		starter_label.position = Vector2(1, 29)
		starter_label.size = Vector2(74, 13)
		starter_label.text = starter_names[index]
		starter_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		starter_label.add_theme_font_size_override("font_size", 7)
		starter_label.add_theme_color_override("font_color", Color(0.93, 0.93, 0.83))
		starter_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(starter_label)
		starter_select_nodes.append(button)
		if selected_pokemon_id == starter_ids[index]:
			button.grab_focus()

	menu_start_button = _make_menu_button(Vector2(46, 133), Vector2(120, 26), "Nueva aventura", Callable(self, "_start_new_game"))
	menu_continue_button = _make_menu_button(Vector2(178, 133), Vector2(120, 26), "Continuar", Callable(self, "_continue_game"))
	menu_continue_button.disabled = not has_saved_game
	menu_quit_button = _make_menu_button(Vector2(114, 169), Vector2(116, 23), "Salir", Callable(self, "_quit_game"))
	var menu_hint := _make_menu_label(Vector2(15, 213), "WASD mover  ·  ESPACIO atacar  ·  M mapa", 8, Color(0.7, 0.76, 0.75))
	menu_hint.size = Vector2(314, 15)
	menu_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_update_starter_selection()


func _make_menu_label(label_position: Vector2, text: String, font_size: int, font_color: Color) -> Label:
	var label := Label.new()
	label.position = label_position
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", font_color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_overlay.add_child(label)
	return label


func _make_menu_button(button_position: Vector2, button_size: Vector2, text: String, callback: Callable) -> Button:
	var button := Button.new()
	button.position = button_position
	button.size = button_size
	button.text = text
	button.add_theme_font_size_override("font_size", 9)
	button.add_theme_color_override("font_color", Color(0.94, 0.92, 0.78))
	button.pressed.connect(callback)
	menu_overlay.add_child(button)
	return button


func _starter_preview_region(pokemon_id: String) -> Rect2i:
	match pokemon_id:
		"charmander": return Rect2i(11, 5, 43, 41)
		"squirtle": return Rect2i(7, 2, 41, 38)
		"bulbasaur": return Rect2i(1, 1, 34, 31)
	return IDLE_RECT


func _select_starter(pokemon_id: String) -> void:
	selected_pokemon_id = pokemon_id
	_update_starter_selection()


func _update_starter_selection() -> void:
	var starter_ids := ["pikachu", "charmander", "squirtle", "bulbasaur"]
	for index in range(starter_select_nodes.size()):
		var button := starter_select_nodes[index] as Button
		button.modulate = Color(1.0, 0.84, 0.45) if starter_ids[index] == selected_pokemon_id else Color.WHITE
	if menu_subtitle:
		match selected_pokemon_id:
			"charmander": menu_subtitle.text = "Nv. 5 · Llamarada lineal · 30 energía"
			"squirtle": menu_subtitle.text = "Nv. 5 · Chorro de caída · 40 energía"
			"bulbasaur": menu_subtitle.text = "Nv. 5 · Bomba de área · consume toda la energía"
			_: menu_subtitle.text = "Nv. 5 · Rayo lineal · 30 energía"


func _set_player_starter(pokemon_id: String) -> void:
	selected_pokemon_id = pokemon_id
	selected_sprite_texture = _starter_texture(selected_pokemon_id)
	frames = SpriteFrames.new()
	for animation in ["idle", "walk", "run", "attack"]:
		frames.add_animation(animation)
		frames.set_animation_speed(animation, 8.0 if animation == "walk" else 11.0 if animation == "run" else 9.0)
		frames.set_animation_loop(animation, animation != "attack")
	for frame_rect in _starter_frame_regions("idle"):
		_add_atlas_frame(selected_sprite_texture, frame_rect, "idle")
	for frame_rect in _starter_frame_regions("walk"):
		_add_atlas_frame(selected_sprite_texture, frame_rect, "walk")
	for frame_rect in _starter_frame_regions("run"):
		_add_atlas_frame(selected_sprite_texture, frame_rect, "run")
	for frame_rect in _starter_frame_regions("attack"):
		_add_atlas_frame(selected_sprite_texture, frame_rect, "attack")
	player.name = _starter_name(selected_pokemon_id)
	player_sprite.sprite_frames = frames
	player_sprite.scale = Vector2.ONE * (0.9 if selected_pokemon_id == "bulbasaur" else 0.76 if selected_pokemon_id == "squirtle" else 0.7)
	player_sprite.play("idle")
	facing_left = false
	_update_player_facing()
	animation_name = "idle"
	_update_inventory_hud()


func _update_player_facing() -> void:
	# Pikachu's source faces right; the three added starter sheets face left.
	var source_faces_left := selected_pokemon_id != "pikachu"
	player_sprite.flip_h = facing_left != source_faces_left


func _start_new_game() -> void:
	game_started = true
	game_won = false
	player_is_dead = false
	player_health = PLAYER_MAX_HEALTH
	player_energy = MAX_ENERGY
	experience = 0
	experience_to_next_level = EXPERIENCE_PER_LEVEL
	player_level = 1
	potions_collected = 0
	restore_all_collected = 0
	revives = 0
	max_revives = 0
	if has_saved_game:
		_create_new_dungeon()
	room_sprite.texture = load(str(ROOMS[current_room_index]["path"]))
	_set_player_starter(selected_pokemon_id)
	player.position = PLAYER_START
	game_over_label.position = Vector2(67, 211)
	game_over_label.size = Vector2(260, 18)
	game_over_label.text = "PIKACHU DEBILITADO - R PARA REINTENTAR"
	game_over_label.add_theme_font_size_override("font_size", 9)
	game_over_label.z_index = 0
	game_over_label.visible = false
	menu_overlay.visible = false
	map_visible = false
	_clear_reward_pickups()
	_clear_geodudes()
	_spawn_obstacles()
	_spawn_geodude()
	_update_health_bars()
	_update_inventory_hud()
	_update_map_panel()
	_save_dungeon_state()
	_show_reward_message("EXPLORA LA MAZMORRA Y DERROTA A SUS ENEMIGOS")
	has_saved_game = true
	saved_pokemon_id = selected_pokemon_id
	menu_continue_button.disabled = false


func _continue_game() -> void:
	if not has_saved_game:
		return
	game_started = true
	player_is_dead = false
	_set_player_starter(saved_pokemon_id)
	selected_pokemon_id = saved_pokemon_id
	_update_starter_selection()
	room_sprite.texture = load(str(ROOMS[current_room_index]["path"]))
	player.position = PLAYER_START
	menu_overlay.visible = false
	map_visible = false
	game_over_label.text = "¡MAZMORRA COMPLETADA!"
	game_over_label.visible = game_won
	_update_map_panel()
	_update_health_bars()
	_update_inventory_hud()
	_save_dungeon_state()


func _quit_game() -> void:
	get_tree().quit()


func _build_revive_panel() -> void:
	revive_panel = ColorRect.new()
	revive_panel.position = Vector2(80, 194)
	revive_panel.size = Vector2(184, 50)
	revive_panel.color = Color(0.05, 0.07, 0.09, 0.94)
	revive_panel.z_index = 20
	revive_panel.visible = false
	add_child(revive_panel)
	revive_prompt = _make_hud_label(Vector2(91, 194), "ELIGE UN REVIVIR")
	revive_prompt.z_index = 21
	revive_prompt.visible = false
	revive_button = _make_revive_button(Vector2(92, 210), false)
	max_revive_button = _make_revive_button(Vector2(92, 227), true)


func _make_revive_button(button_position: Vector2, use_max: bool) -> Button:
	var button := Button.new()
	button.position = button_position
	button.size = Vector2(160, 17)
	button.z_index = 21
	button.add_theme_font_size_override("font_size", 7)
	button.add_theme_color_override("font_color", Color(0.96, 0.92, 0.76))
	button.add_theme_color_override("font_hover_color", Color(1.0, 0.88, 0.35))
	button.add_theme_stylebox_override("normal", _transparent_button_style(Color(0, 0, 0, 0)))
	button.add_theme_stylebox_override("hover", _transparent_button_style(Color(0.10, 0.12, 0.10, 0.24)))
	button.add_theme_stylebox_override("pressed", _transparent_button_style(Color(0.10, 0.12, 0.10, 0.36)))
	button.add_theme_stylebox_override("focus", _transparent_button_style(Color(0, 0, 0, 0)))
	button.pressed.connect(_revive_player.bind(use_max))
	add_child(button)
	return button


func _transparent_button_style(background_color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background_color
	style.set_content_margin_all(1.0)
	return style


func _make_hud_label(label_position: Vector2, label_text: String) -> Label:
	var label := Label.new()
	label.position = label_position
	label.text = label_text
	label.add_theme_font_size_override("font_size", 8)
	label.add_theme_color_override("font_color", Color(0.95, 0.91, 0.76))
	label.z_index = 10
	add_child(label)
	return label


func _make_hud_icon(texture_path: String, icon_position: Vector2, icon_size: Vector2 = Vector2(12, 12)) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = load(texture_path) as Texture2D
	icon.position = icon_position
	icon.size = icon_size
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.z_index = 10
	add_child(icon)
	return icon


func _make_xp_bar(bar_position: Vector2) -> ColorRect:
	var background := ColorRect.new()
	background.position = bar_position
	background.size = Vector2(104, 5)
	background.color = Color(0.02, 0.04, 0.05, 0.9)
	background.z_index = 9
	add_child(background)
	var fill := ColorRect.new()
	fill.position = bar_position + Vector2(1, 1)
	fill.size = Vector2(102, 3)
	fill.color = Color(0.94, 0.79, 0.24)
	fill.z_index = 10
	add_child(fill)
	return fill


func _make_energy_bar(bar_position: Vector2) -> ColorRect:
	var background := ColorRect.new()
	background.position = bar_position
	background.size = Vector2(106, 6)
	background.color = Color(0.02, 0.04, 0.05, 0.9)
	background.z_index = 9
	add_child(background)
	var fill := ColorRect.new()
	fill.position = bar_position + Vector2(1, 1)
	fill.size = Vector2(104, 4)
	fill.color = Color(0.23, 0.80, 0.94)
	fill.z_index = 10
	add_child(fill)
	return fill


func _make_health_bar(bar_position: Vector2, fill_color: Color, is_enemy_bar: bool = false) -> ColorRect:
	var background := ColorRect.new()
	background.position = bar_position
	background.size = Vector2(106, 8)
	background.color = Color(0.08, 0.09, 0.11, 0.48)
	background.z_index = 9
	add_child(background)
	if is_enemy_bar:
		geodude_health_background = background
	var fill := ColorRect.new()
	fill.position = bar_position + Vector2(1, 1)
	fill.size = Vector2(104, 6)
	fill.color = fill_color
	fill.z_index = 10
	add_child(fill)
	return fill


func _update_health_bars() -> void:
	if player_health_fill:
		player_health_label.text = "%s %d/%d" % [_starter_name(selected_pokemon_id).to_upper(), int(player_health), int(PLAYER_MAX_HEALTH)]
		player_health_fill.size.x = 104.0 * player_health / PLAYER_MAX_HEALTH
	if geodude_health_fill:
		var alive_states: Array[Dictionary] = []
		for state in geodudes:
			if is_instance_valid(state["body"]):
				alive_states.append(state)
		var enemy_alive := not alive_states.is_empty()
		geodude_health_label.visible = enemy_alive
		geodude_health_background.visible = enemy_alive
		geodude_health_fill.visible = enemy_alive
		if enemy_alive:
			var nearest_state: Dictionary = alive_states[0]
			for state in alive_states:
				if state["body"].position.distance_squared_to(player.position) < nearest_state["body"].position.distance_squared_to(player.position):
					nearest_state = state
			geodude_health_label.text = "GEODUDE x%d" % alive_states.size()
			geodude_health_fill.size.x = 104.0 * float(nearest_state["health"]) / float(nearest_state["max_health"])


func _update_inventory_hud() -> void:
	if xp_label:
		xp_label.text = "NIV. %d  XP %d/%d" % [player_level, experience, experience_to_next_level]
	if xp_bar_fill:
		xp_bar_fill.size.x = 102.0 * float(experience) / float(experience_to_next_level)
	if potion_count_label:
		potion_count_label.text = "P:%d" % potions_collected
	if restore_all_count_label:
		restore_all_count_label.text = "RA:%d" % restore_all_collected
	if revive_inventory_label:
		revive_inventory_label.text = "R:%d" % revives
	if max_revive_count_label:
		max_revive_count_label.text = "MR:%d" % max_revives
	_update_energy_hud()


func _update_energy_hud() -> void:
	if energy_label:
		energy_label.text = "ENE %d" % int(round(player_energy))
	if energy_fill:
		energy_fill.size.x = 104.0 * player_energy / MAX_ENERGY


func _build_room() -> void:
	room_sprite = Sprite2D.new()
	room_sprite.name = "CaveRoomBackground"
	room_sprite.texture = load(str(ROOMS[current_room_index]["path"]))
	room_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	room_sprite.position = VIEW_SIZE / 2.0
	room_sprite.z_index = -5
	world_root.add_child(room_sprite)


func _setup_obstacles() -> void:
	rock_texture = load("res://assets/objects/rock.png") as Texture2D
	ice_texture = load("res://assets/objects/ice_crystals.png") as Texture2D
	obstacle_container = Node2D.new()
	obstacle_container.name = "RoomObstacles"
	obstacle_container.z_index = 1
	world_root.add_child(obstacle_container)


func _setup_enemy_container() -> void:
	enemy_container = Node2D.new()
	enemy_container.name = "Enemies"
	enemy_container.z_index = 1
	world_root.add_child(enemy_container)


func _setup_reward_container() -> void:
	reward_container = Node2D.new()
	reward_container.name = "RewardPickups"
	reward_container.z_index = 2
	world_root.add_child(reward_container)


func _spawn_obstacles() -> void:
	for obstacle in obstacle_container.get_children():
		obstacle.queue_free()

	var placed_positions: Array[Vector2] = []
	spawned_obstacle_positions.clear()
	var target_count := rng.randi_range(3, 6)
	var attempts := 0
	while placed_positions.size() < target_count and attempts < target_count * 30:
		attempts += 1
		var candidate := Vector2(rng.randf_range(63.0, 281.0), rng.randf_range(50.0, 141.0))
		if _is_safe_obstacle_position(candidate):
			continue
		var overlaps := false
		for existing_position in placed_positions:
			if candidate.distance_to(existing_position) < 24.0:
				overlaps = true
				break
		if overlaps:
			continue
		placed_positions.append(candidate)
		spawned_obstacle_positions.append(candidate)
		_create_obstacle(candidate)


func _is_safe_obstacle_position(candidate_position: Vector2) -> bool:
	if candidate_position.distance_to(PLAYER_START) < 27.0:
		return true
	var exits: Array = ROOMS[current_room_index]["exits"]
	for exit_direction in exits:
		match exit_direction:
			"north":
				if absf(candidate_position.x - DOOR_CENTER_X) < 25.0 and candidate_position.y < 59.0:
					return true
			"south":
				if absf(candidate_position.x - DOOR_CENTER_X) < 25.0 and candidate_position.y > 133.0:
					return true
			"west":
				if candidate_position.x < 64.0 and absf(candidate_position.y - DOOR_CENTER_Y) < 23.0:
					return true
			"east":
				if candidate_position.x > VIEW_SIZE.x - 64.0 and absf(candidate_position.y - DOOR_CENTER_Y) < 23.0:
					return true
	return false


func _create_obstacle(obstacle_position: Vector2) -> void:
	var room_obstacle_style := str(ROOMS[current_room_index]["obstacles"])
	var use_ice := room_obstacle_style == "ice"
	if room_obstacle_style == "mixed":
		use_ice = rng.randi_range(0, 1) == 1
	var texture := ice_texture if use_ice else rock_texture
	if texture == null:
		return

	var obstacle_scale := rng.randf_range(0.85, 1.1)
	var obstacle := StaticBody2D.new()
	obstacle.position = obstacle_position
	obstacle.collision_layer = 1
	obstacle.collision_mask = 1
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = (11.0 if use_ice else 10.5) * obstacle_scale
	collision.shape = shape
	collision.position = Vector2(0, 3.0 * obstacle_scale)
	obstacle.add_child(collision)

	var shadow := Polygon2D.new()
	shadow.polygon = PackedVector2Array([
		Vector2(-8, 2), Vector2(-6, 0), Vector2(0, -1),
		Vector2(6, 0), Vector2(8, 2), Vector2(6, 4),
		Vector2(0, 5), Vector2(-6, 4),
	])
	shadow.color = Color(0.12, 0.13, 0.15, 0.48)
	shadow.position.y = 5.0 * obstacle_scale
	obstacle.add_child(shadow)

	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2.ONE * obstacle_scale
	sprite.modulate = _obstacle_tint()
	sprite.position.y = -2.0 * obstacle_scale
	sprite.z_index = 1
	obstacle.add_child(sprite)
	obstacle_container.add_child(obstacle)


func _obstacle_tint() -> Color:
	match current_room_index:
		1: return Color(0.91, 1.0, 0.84)
		2: return Color(1.12, 0.84, 0.70)
		5: return Color(0.86, 1.0, 0.93)
		6: return Color(0.82, 0.84, 1.0)
		7: return Color(1.0, 0.93, 0.84)
		8: return Color(0.95, 0.87, 0.79)
	return Color.WHITE


func _spawn_geodude() -> void:
	_clear_geodudes()
	if _current_room_is_cleared():
		_update_health_bars()
		return
	var enemy_count := _enemy_count_for_level()
	var enemy_level := player_level + 2 if current_room_id == exit_room_id else player_level
	var spawn_positions: Array[Vector2] = []
	for enemy_index in range(enemy_count):
		var candidate := _find_geodude_spawn(spawn_positions, enemy_index)
		spawn_positions.append(candidate)
		_create_geodude(candidate, enemy_index, enemy_level)
	_update_health_bars()


func _enemy_count_for_level() -> int:
	var count := 1
	if player_level >= 2:
		var second_enemy_chance := clampf(0.12 + 0.07 * float(player_level - 1), 0.0, 0.8)
		if rng.randf() < second_enemy_chance:
			count = 2
	if count == 2 and player_level >= 4:
		var third_enemy_chance := clampf(0.06 * float(player_level - 3), 0.0, 0.45)
		if rng.randf() < third_enemy_chance:
			count = 3
	return mini(count, MAX_GEODUDES_PER_ROOM)


func _find_geodude_spawn(existing_positions: Array[Vector2], enemy_index: int) -> Vector2:
	for attempt in range(100):
		var option := Vector2(rng.randf_range(65.0, 279.0), rng.randf_range(48.0, 143.0))
		if option.distance_to(player.position) < 68.0 or _is_safe_obstacle_position(option):
			continue
		var overlaps := false
		for obstacle_position in spawned_obstacle_positions:
			if option.distance_to(obstacle_position) < 28.0:
				overlaps = true
				break
		if overlaps:
			continue
		for other_position in existing_positions:
			if option.distance_to(other_position) < 36.0:
				overlaps = true
				break
		if not overlaps:
			return option
	var fallbacks: Array[Vector2] = [Vector2(268, 100), Vector2(76, 54), Vector2(268, 141)]
	return fallbacks[enemy_index % fallbacks.size()]


func _create_geodude(candidate: Vector2, index: int, enemy_level: int) -> void:
	var max_health := _geodude_health_for_level(enemy_level)
	var attack_damage := _geodude_attack_for_level(enemy_level)
	var enemy := CharacterBody2D.new()
	enemy.name = "Geodude_%d" % (index + 1)
	enemy.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	enemy.collision_layer = 2
	enemy.collision_mask = 3
	enemy.position = candidate
	var enemy_collision := CollisionShape2D.new()
	var enemy_shape := CircleShape2D.new()
	enemy_shape.radius = 10.0
	enemy_collision.shape = enemy_shape
	enemy_collision.position.y = 2.0
	enemy.add_child(enemy_collision)

	var facing := Vector2.RIGHT if player.position.x >= candidate.x else Vector2.LEFT
	var vision_cone := _make_vision_cone()
	vision_cone.rotation = facing.angle()
	enemy.add_child(vision_cone)
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = geodude_frames
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2(0.68, 0.68)
	sprite.z_index = 2
	sprite.flip_h = facing.x < 0.0
	enemy.add_child(sprite)
	sprite.play("idle")
	var level_label := Label.new()
	level_label.position = Vector2(-18.0, -29.0)
	level_label.size = Vector2(36.0, 10.0)
	level_label.text = "Nv. %d" % enemy_level
	level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	level_label.add_theme_font_size_override("font_size", 7)
	level_label.add_theme_color_override("font_color", Color(1.0, 0.91, 0.55))
	level_label.add_theme_color_override("font_shadow_color", Color(0.04, 0.04, 0.05, 0.95))
	level_label.add_theme_constant_override("shadow_offset_x", 1)
	level_label.add_theme_constant_override("shadow_offset_y", 1)
	level_label.z_index = 4
	level_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	enemy.add_child(level_label)
	enemy_container.add_child(enemy)
	geodudes.append({
		"body": enemy,
		"sprite": sprite,
		"level_label": level_label,
		"vision": vision_cone,
		"health": max_health,
		"max_health": max_health,
		"damage": attack_damage,
		"level": enemy_level,
		"attack_cooldown": rng.randf_range(0.45, 0.9),
		"attack_timer": 0.0,
		"facing": facing,
		"patrol_direction": facing,
		"patrol_timer": rng.randf_range(0.3, 0.8),
	})


func _geodude_health_for_level(enemy_level: int) -> int:
	var level_bonus := maxi(0, enemy_level - 1)
	return int(round(GEODUDE_MAX_HEALTH * pow(1.0 + GEODUDE_HEALTH_PER_LEVEL, float(level_bonus))))


func _geodude_attack_for_level(enemy_level: int) -> float:
	var level_bonus := maxi(0, enemy_level - 1)
	return GEODUDE_ATTACK_DAMAGE * pow(1.0 + GEODUDE_DAMAGE_PER_LEVEL, float(level_bonus))


func _current_room_is_cleared() -> bool:
	if not dungeon_rooms.has(current_room_id):
		return false
	return bool(dungeon_rooms[current_room_id].get("cleared", false))


func _mark_current_room_cleared() -> void:
	if not dungeon_rooms.has(current_room_id):
		return
	var current_room: Dictionary = dungeon_rooms[current_room_id]
	current_room["cleared"] = true
	dungeon_rooms[current_room_id] = current_room
	_save_dungeon_state()
	_update_map_panel()


func _complete_dungeon() -> void:
	if game_won:
		return
	game_won = true
	player.velocity = Vector2.ZERO
	game_over_label.position = Vector2(24, 99)
	game_over_label.size = Vector2(296, 40)
	game_over_label.text = "¡SALIDA ENCONTRADA!\nMAZMORRA COMPLETADA"
	game_over_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	game_over_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	game_over_label.add_theme_font_size_override("font_size", 12)
	game_over_label.add_theme_color_override("font_shadow_color", Color(0.02, 0.03, 0.04, 1.0))
	game_over_label.add_theme_constant_override("shadow_offset_x", 1)
	game_over_label.add_theme_constant_override("shadow_offset_y", 1)
	game_over_label.z_index = 40
	game_over_label.visible = true
	_update_map_panel()
	_save_dungeon_state()


func _raise_active_geodudes(levels_gained: int) -> void:
	for enemy_state_index in range(geodudes.size()):
		var enemy_state: Dictionary = geodudes[enemy_state_index]
		var enemy: CharacterBody2D = enemy_state["body"]
		if not is_instance_valid(enemy):
			continue
		var old_max_health := float(enemy_state["max_health"])
		var new_level := int(enemy_state["level"]) + levels_gained
		var new_max_health := _geodude_health_for_level(new_level)
		var health_ratio := float(enemy_state["health"]) / old_max_health if old_max_health > 0.0 else 1.0
		enemy_state["level"] = new_level
		enemy_state["max_health"] = new_max_health
		enemy_state["health"] = maxi(1, int(round(float(new_max_health) * health_ratio)))
		enemy_state["damage"] = _geodude_attack_for_level(new_level)
		var level_label: Label = enemy_state["level_label"]
		level_label.text = "Nv. %d" % new_level
		geodudes[enemy_state_index] = enemy_state
	_update_health_bars()


func _clear_geodudes() -> void:
	for state in geodudes:
		var enemy: CharacterBody2D = state["body"]
		if is_instance_valid(enemy):
			enemy.queue_free()
	geodudes.clear()


func _make_vision_cone() -> Polygon2D:
	var cone := Polygon2D.new()
	var points := PackedVector2Array([Vector2.ZERO])
	var steps := 14
	for step in range(steps + 1):
		var angle_degrees := -GEODUDE_VISION_HALF_ANGLE + (GEODUDE_VISION_HALF_ANGLE * 2.0 * step / steps)
		points.append(Vector2.RIGHT.rotated(deg_to_rad(angle_degrees)) * GEODUDE_VISION_RANGE)
	cone.polygon = points
	cone.color = Color(0.93, 0.24, 0.17, 0.10)
	cone.z_index = -1
	return cone


func _update_geodude(delta: float) -> void:
	for index in range(geodudes.size()):
		if player_is_dead:
			return
		var state: Dictionary = geodudes[index]
		var enemy: CharacterBody2D = state["body"]
		if not is_instance_valid(enemy):
			continue
		var sprite: AnimatedSprite2D = state["sprite"]
		var vision: Polygon2D = state["vision"]
		state["attack_cooldown"] = maxf(0.0, float(state["attack_cooldown"]) - delta)
		state["attack_timer"] = maxf(0.0, float(state["attack_timer"]) - delta)
		if state["attack_timer"] == 0.0 and sprite.animation == "attack":
			sprite.play("idle")
		state["patrol_timer"] = maxf(0.0, float(state["patrol_timer"]) - delta)

		var to_player := player.position - enemy.position
		if _geodude_sees_player(state, to_player):
			state["facing"] = to_player.normalized()
			if to_player.length() <= GEODUDE_ATTACK_RANGE:
				enemy.velocity = Vector2.ZERO
				if float(state["attack_cooldown"]) <= 0.0:
					state["attack_cooldown"] = GEODUDE_ATTACK_COOLDOWN
					state["attack_timer"] = 0.42
					sprite.play("attack")
					_damage_player(float(state["damage"]))
			else:
				enemy.velocity = state["facing"] * GEODUDE_CHASE_SPEED
		else:
			if float(state["patrol_timer"]) <= 0.0 or enemy.get_slide_collision_count() > 0:
				var directions := [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]
				state["patrol_direction"] = directions[rng.randi_range(0, directions.size() - 1)]
				state["patrol_timer"] = rng.randf_range(0.7, 1.8)
			state["facing"] = state["patrol_direction"]
			enemy.velocity = state["patrol_direction"] * GEODUDE_PATROL_SPEED
		if sprite.animation != "attack":
			sprite.flip_h = state["facing"].x < 0.0
		vision.rotation = state["facing"].angle()
		enemy.move_and_slide()
		enemy.position.x = clampf(enemy.position.x, 44.0, VIEW_SIZE.x - 44.0)
		enemy.position.y = clampf(enemy.position.y, 42.0, VIEW_SIZE.y - 43.0)
		geodudes[index] = state


func _geodude_sees_player(state: Dictionary, to_player: Vector2) -> bool:
	if to_player.length() > GEODUDE_VISION_RANGE:
		return false
	if state["facing"].normalized().dot(to_player.normalized()) < cos(deg_to_rad(GEODUDE_VISION_HALF_ANGLE)):
		return false
	return _has_clear_path(state["body"].global_position, player.global_position)


func _try_player_attack() -> void:
	if player_attack_cooldown > 0.0:
		return
	player_attack_cooldown = PLAYER_ATTACK_COOLDOWN
	player_attack_timer = 0.36
	animation_name = "attack"
	player_sprite.play("attack")
	var facing_sign := -1.0 if facing_left else 1.0
	var nearest_enemy: CharacterBody2D
	var nearest_distance := PLAYER_ATTACK_RANGE + 1.0
	for state in geodudes:
		var enemy: CharacterBody2D = state["body"]
		if not is_instance_valid(enemy):
			continue
		var to_enemy := enemy.position - player.position
		if to_enemy.length() > PLAYER_ATTACK_RANGE or absf(to_enemy.y) > 24.0:
			continue
		if to_enemy.x * facing_sign < -3.0:
			continue
		if to_enemy.length() < nearest_distance and _has_clear_path(player.global_position, enemy.global_position):
			nearest_enemy = enemy
			nearest_distance = to_enemy.length()
	if nearest_enemy != null:
		_damage_geodude(nearest_enemy, _player_attack_damage())


func _player_attack_damage() -> float:
	return PLAYER_ATTACK_DAMAGE * (1.0 + 0.10 * float(player_level - 1))


func _try_dash() -> void:
	if player_energy < DASH_ENERGY_COST:
		_show_reward_message("Energía insuficiente para dash")
		return
	player_energy -= DASH_ENERGY_COST
	energy_regen_delay = ENERGY_REGEN_DELAY
	dash_direction = last_move_direction
	dash_timer = DASH_DURATION
	_update_energy_hud()


func _try_electric_attack() -> void:
	if selected_pokemon_id != "pikachu":
		return
	if player_level < 5 or player_attack_cooldown > 0.0:
		return
	if player_energy < ELECTRIC_RAY_ENERGY_COST:
		_show_reward_message("Energía insuficiente para el rayo")
		return
	player_energy -= ELECTRIC_RAY_ENERGY_COST
	energy_regen_delay = ENERGY_REGEN_DELAY
	_update_energy_hud()
	if electric_sound_player:
		electric_sound_player.play()
	player_attack_cooldown = 0.72
	player_attack_timer = 0.36
	animation_name = "attack"
	player_sprite.play("attack")
	var direction := Vector2.LEFT if facing_left else Vector2.RIGHT
	var bolt := Area2D.new()
	bolt.name = "PikachuElectricRay"
	bolt.collision_layer = 0
	bolt.collision_mask = 2
	bolt.position = player.position + direction * 8.0
	bolt.rotation = direction.angle()
	bolt.set_meta("damage", _player_attack_damage() * 1.35)
	var hitbox := CollisionShape2D.new()
	var hitbox_shape := RectangleShape2D.new()
	hitbox_shape.size = Vector2(58.0, 16.0)
	hitbox.shape = hitbox_shape
	hitbox.position = Vector2(27.0, 0.0)
	bolt.add_child(hitbox)
	var ray_sprite := Sprite2D.new()
	ray_sprite.texture = _atlas_texture(selected_sprite_texture, LIGHTNING_RECT)
	ray_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ray_sprite.scale = Vector2(0.48, 0.48)
	ray_sprite.position = Vector2(27.0, 0.0)
	ray_sprite.rotation = deg_to_rad(90.0)
	ray_sprite.z_index = 5
	bolt.add_child(ray_sprite)
	bolt.body_entered.connect(_on_electric_ray_hit.bind(bolt))
	world_root.add_child(bolt)
	var tween := create_tween()
	tween.tween_property(bolt, "position", bolt.position + direction * 22.0, 0.18)
	tween.tween_callback(bolt.queue_free)


func _try_special_attack() -> void:
	if player_level < 5:
		_show_reward_message("Habilidad especial disponible en nivel 5")
		return
	match selected_pokemon_id:
		"pikachu": _try_electric_attack()
		"charmander": _try_fire_attack()
		"squirtle": _try_water_attack()
		"bulbasaur": _try_bulbasaur_bomb()


func _prepare_starter_special(energy_cost: float, special_name: String) -> bool:
	if player_attack_cooldown > 0.0:
		return false
	if player_energy < energy_cost:
		_show_reward_message("Energía insuficiente para " + special_name)
		return false
	player_energy -= energy_cost
	energy_regen_delay = ENERGY_REGEN_DELAY
	player_attack_cooldown = 0.85
	player_attack_timer = 0.40
	animation_name = "attack"
	player_sprite.play("attack")
	_update_energy_hud()
	return true


func _try_fire_attack() -> void:
	if not _prepare_starter_special(30.0, "Lanzallamas"):
		return
	var direction := Vector2.LEFT if facing_left else Vector2.RIGHT
	var projectile := Area2D.new()
	projectile.name = "CharmanderFireball"
	projectile.collision_layer = 0
	projectile.collision_mask = 2
	projectile.position = player.position + direction * 13.0
	projectile.rotation = direction.angle()
	projectile.set_meta("damage", _player_attack_damage() * 1.5)
	var shape := CircleShape2D.new()
	shape.radius = 12.0
	var collision := CollisionShape2D.new()
	collision.shape = shape
	projectile.add_child(collision)
	var flame := AnimatedSprite2D.new()
	flame.sprite_frames = fire_effect_frames
	flame.animation = "effect"
	flame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	flame.scale = Vector2(0.13, 0.15)
	flame.rotation = deg_to_rad(90.0)
	projectile.add_child(flame)
	flame.play("effect")
	projectile.body_entered.connect(_on_starter_projectile_hit.bind(projectile))
	world_root.add_child(projectile)
	var projectile_tween := create_tween()
	projectile_tween.tween_property(projectile, "position", projectile.position + direction * 88.0, 0.52)
	projectile_tween.tween_callback(projectile.queue_free)


func _try_water_attack() -> void:
	if not _prepare_starter_special(40.0, "Chorro de Agua"):
		return
	var direction := Vector2.LEFT if facing_left else Vector2.RIGHT
	var impact_position := player.position + direction * 55.0
	var splash := AnimatedSprite2D.new()
	splash.name = "SquirtleWaterImpact"
	splash.sprite_frames = water_effect_frames
	splash.animation = "effect"
	splash.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	splash.scale = Vector2(0.40, 0.38)
	splash.position = impact_position + Vector2(0, -48)
	splash.modulate = Color(0.78, 0.93, 1.0, 0.95)
	splash.z_index = 5
	world_root.add_child(splash)
	splash.play("effect")
	var fall_tween := create_tween()
	fall_tween.tween_property(splash, "position", impact_position, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall_tween.tween_callback(_damage_enemies_in_radius.bind(impact_position, 30.0, _player_attack_damage() * 1.8))
	fall_tween.tween_property(splash, "scale", Vector2(0.58, 0.20), 0.16)
	fall_tween.parallel().tween_property(splash, "modulate:a", 0.0, 0.16)
	fall_tween.tween_callback(splash.queue_free)


func _try_bulbasaur_bomb() -> void:
	if not _prepare_starter_special(MAX_ENERGY, "Bomba de Semillas"):
		return
	var explosion := AnimatedSprite2D.new()
	explosion.name = "BulbasaurSeedBomb"
	explosion.sprite_frames = bulbasaur_bomb_frames
	explosion.animation = "effect"
	explosion.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	explosion.scale = Vector2(0.30, 0.30)
	explosion.position = player.position
	explosion.z_index = 6
	world_root.add_child(explosion)
	explosion.play("effect")
	_damage_enemies_in_radius(player.position, BULBASAUR_BOMB_RADIUS, _player_attack_damage() * 4.0)
	var bomb_tween := create_tween()
	bomb_tween.tween_property(explosion, "scale", Vector2(0.48, 0.48), 0.24)
	bomb_tween.parallel().tween_property(explosion, "modulate:a", 0.0, 0.34)
	bomb_tween.tween_callback(explosion.queue_free)


func _on_starter_projectile_hit(body: Node2D, projectile: Area2D) -> void:
	if not is_instance_valid(projectile) or not (body is CharacterBody2D):
		return
	var enemy := body as CharacterBody2D
	if not _has_clear_path(player.global_position, enemy.global_position):
		return
	_damage_geodude(enemy, float(projectile.get_meta("damage")))
	projectile.queue_free()


func _damage_enemies_in_radius(center: Vector2, radius: float, damage: float) -> void:
	var hit_targets: Array[CharacterBody2D] = []
	for enemy_state in geodudes:
		var enemy: CharacterBody2D = enemy_state["body"]
		if is_instance_valid(enemy) and enemy.position.distance_to(center) <= radius:
			hit_targets.append(enemy)
	for enemy in hit_targets:
		if is_instance_valid(enemy) and _has_clear_path(center, enemy.global_position):
			_damage_geodude(enemy, damage)


func _on_electric_ray_hit(body: Node2D, bolt: Area2D) -> void:
	if not is_instance_valid(bolt):
		return
	var enemy := body as CharacterBody2D
	if enemy == null or not _has_clear_path(player.global_position, enemy.global_position):
		return
	_damage_geodude(enemy, float(bolt.get_meta("damage")))


func _has_clear_path(from_position: Vector2, to_position: Vector2) -> bool:
	var query := PhysicsRayQueryParameters2D.create(from_position, to_position, 1)
	query.exclude = [player.get_rid()]
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func _damage_geodude(enemy: CharacterBody2D, amount: float) -> void:
	if enemy == null or not is_instance_valid(enemy):
		return
	for index in range(geodudes.size()):
		var state: Dictionary = geodudes[index]
		if state["body"] != enemy:
			continue
		state["health"] = maxf(0.0, float(state["health"]) - amount)
		if float(state["health"]) <= 0.0:
			var defeated_position := enemy.position
			enemy.queue_free()
			geodudes.remove_at(index)
			_award_geodude_rewards(defeated_position)
			if geodudes.is_empty():
				_mark_current_room_cleared()
		else:
			geodudes[index] = state
		break
	_update_health_bars()


func _damage_player(amount: float) -> void:
	if player_is_dead:
		return
	player_health = maxf(0.0, player_health - amount)
	_update_health_bars()
	_save_dungeon_state()
	if player_health == 0.0:
		player_is_dead = true
		player.velocity = Vector2.ZERO
		_open_death_menu()


func _award_geodude_rewards(drop_position: Vector2) -> void:
	var previous_level := player_level
	experience += EXPERIENCE_PER_GEODUDE
	while experience >= experience_to_next_level:
		experience -= experience_to_next_level
		player_level += 1
		experience_to_next_level *= 2
	var levels_gained := player_level - previous_level
	if levels_gained > 0:
		_raise_active_geodudes(levels_gained)
	if levels_gained > 0 and level_up_sound_player:
		level_up_sound_player.play()
	var reward_text := "+%d XP" % EXPERIENCE_PER_GEODUDE
	if player_level > previous_level:
		reward_text += "  NIV.%d" % player_level
		if previous_level < 5 and player_level >= 5:
			reward_text += "  ¡RAYO K!"
	var roll := rng.randf()
	var drop_type := ""
	if roll < 0.10:
		drop_type = "potion"
	elif roll < 0.15:
		drop_type = "max_potion"
	elif roll < 0.18:
		drop_type = "revive"
	elif roll < 0.20:
		drop_type = "max_revive"
	if not drop_type.is_empty():
		_spawn_reward_pickup(drop_type, drop_position)
		reward_text += "  OBJETO"
	_show_reward_message(reward_text)
	_update_inventory_hud()
	_save_dungeon_state()


func _spawn_reward_pickup(item_type: String, pickup_position: Vector2) -> void:
	var pickup := Node2D.new()
	pickup.name = "Reward_" + item_type
	pickup.position = pickup_position
	var area := Area2D.new()
	area.collision_layer = 2
	area.collision_mask = 1
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 8.0
	collision.shape = shape
	area.add_child(collision)
	var sprite := Sprite2D.new()
	var icon_path := "res://assets/items/potion.png"
	if item_type == "max_potion":
		icon_path = "res://assets/items/restore_all.png"
	elif item_type == "revive":
		icon_path = "res://assets/items/revive.png"
	elif item_type == "max_revive":
		icon_path = "res://assets/items/max_revive.png"
	sprite.texture = load(icon_path) as Texture2D
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2(0.5, 0.5)
	sprite.z_index = 1
	area.add_child(sprite)
	area.body_entered.connect(_on_reward_pickup_body_entered.bind(item_type, pickup))
	pickup.add_child(area)
	reward_container.add_child(pickup)


func _on_reward_pickup_body_entered(body: Node2D, item_type: String, pickup: Node2D) -> void:
	if body != player or not is_instance_valid(pickup):
		return
	if (item_type == "revive" or item_type == "max_revive") and _revive_count() >= MAX_REVIVES:
		_show_reward_message("Inventario de revivir lleno (máx. 5)")
		return
	match item_type:
		"potion":
			potions_collected += 1
			_restore_player_health(minf(PLAYER_MAX_HEALTH, player_health + 20.0))
		"max_potion":
			restore_all_collected += 1
			_restore_player_health(PLAYER_MAX_HEALTH)
		"revive": revives += 1
		"max_revive": max_revives += 1
	pickup.queue_free()
	var item_names := {
		"potion": "Poción",
		"max_potion": "Restaurar Todo",
		"revive": "Revivir",
		"max_revive": "Revivir Máximo",
	}
	if item_type == "potion":
		_show_reward_message("Poción usada al recogerla: +20 HP")
	elif item_type == "max_potion":
		_show_reward_message("Restaurar Todo: vida completa")
	else:
		_show_reward_message("Recogiste: " + item_names[item_type])
	_update_inventory_hud()
	_save_dungeon_state()


func _clear_reward_pickups() -> void:
	if reward_container == null:
		return
	for pickup in reward_container.get_children():
		pickup.queue_free()


func _show_reward_message(message: String) -> void:
	reward_label.text = message
	reward_label.visible = true
	reward_message_timer = 2.5


func _revive_count() -> int:
	return revives + max_revives


func _open_death_menu() -> void:
	game_over_label.visible = false
	if _revive_count() == 1:
		_revive_player(max_revives == 1)
	elif _revive_count() > 1:
		revive_panel.visible = true
		revive_prompt.visible = true
		revive_button.visible = revives > 0
		max_revive_button.visible = max_revives > 0
		if revives > 0:
			revive_button.text = "Revivir: recuperar 50% (%d)" % revives
		if max_revives > 0:
			max_revive_button.text = "Revivir Máximo: recuperar 100% (%d)" % max_revives
	else:
		game_over_label.visible = true


func _revive_player(use_max: bool) -> void:
	if use_max and max_revives <= 0:
		return
	if not use_max and revives <= 0:
		return
	if use_max:
		max_revives -= 1
		_restore_player_health(PLAYER_MAX_HEALTH)
	else:
		revives -= 1
		player_health = PLAYER_MAX_HEALTH * 0.5
	player_is_dead = false
	game_over_label.visible = false
	revive_panel.visible = false
	revive_prompt.visible = false
	revive_button.visible = false
	max_revive_button.visible = false
	_show_reward_message("¡Pikachu revivió!")
	_update_health_bars()
	_update_inventory_hud()
	_save_dungeon_state()


func _restore_player_health(target_health: float) -> void:
	var was_below_full_health := player_health < PLAYER_MAX_HEALTH
	player_health = clampf(target_health, 0.0, PLAYER_MAX_HEALTH)
	if was_below_full_health and player_health >= PLAYER_MAX_HEALTH and full_health_sound_player:
		full_health_sound_player.play()
	_update_health_bars()


func _restart_game() -> void:
	player_is_dead = false
	player_health = PLAYER_MAX_HEALTH
	player_energy = MAX_ENERGY
	energy_regen_delay = 0.0
	dash_timer = 0.0
	player.position = PLAYER_START
	player.velocity = Vector2.ZERO
	game_over_label.visible = false
	revive_panel.visible = false
	revive_prompt.visible = false
	_clear_reward_pickups()
	_clear_geodudes()
	call_deferred("_spawn_room_entities")
	_update_health_bars()
	_update_energy_hud()
	_save_dungeon_state()


func _change_room(exit_direction: String) -> void:
	if room_transitioning:
		return
	if not geodudes.is_empty():
		if reward_message_timer <= 0.0:
			_show_reward_message("DERROTA A TODOS LOS ENEMIGOS PARA ABRIR LAS SALIDAS")
		match exit_direction:
			"west": player.position.x = 38.0
			"east": player.position.x = VIEW_SIZE.x - 38.0
			"north": player.position.y = 38.0
			"south": player.position.y = VIEW_SIZE.y - 38.0
		player.velocity = Vector2.ZERO
		return
	if not _is_dungeon_graph_valid():
		push_error("Se canceló el cambio de sala porque el mapa guardado no es válido")
		return
	var current_room: Dictionary = dungeon_rooms[current_room_id]
	var current_connections: Dictionary = current_room.get("connections", {})
	if not current_connections.has(exit_direction):
		push_warning("No hay una conexión guardada por la salida: " + exit_direction)
		return
	var entry_direction := _opposite_direction(exit_direction)
	var next_room_id := str(current_connections[exit_direction])
	var destination_room: Dictionary = dungeon_rooms.get(next_room_id, {})
	var destination_connections: Dictionary = destination_room.get("connections", {})
	var source_position := _room_grid_position(current_room)
	var destination_position := _room_grid_position(destination_room)
	if destination_position != source_position + _map_direction_step(exit_direction) or str(destination_connections.get(entry_direction, "")) != current_room_id:
		push_error("Las puertas de %s y %s no coinciden" % [current_room_id, next_room_id])
		return
	var leaving_exit_room := current_room_id == exit_room_id
	_save_dungeon_state()
	_update_map_panel()
	room_transitioning = true
	player.velocity = Vector2.ZERO
	player_sprite.play("idle")
	animation_name = "idle"
	if room_door_sound_player:
		room_door_sound_player.play()
	var zoom_scale := Vector2.ONE * ROOM_TRANSITION_ZOOM
	var focus_position := VIEW_SIZE / 2.0
	var exit_position := _exit_position(exit_direction)
	var zoom_position := focus_position - exit_position * ROOM_TRANSITION_ZOOM
	var zoom_in := create_tween().set_parallel(true)
	zoom_in.tween_property(world_root, "scale", zoom_scale, ROOM_TRANSITION_SECONDS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	zoom_in.tween_property(world_root, "position", zoom_position, ROOM_TRANSITION_SECONDS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	zoom_in.finished.connect(_finish_room_transition.bind(entry_direction, next_room_id, leaving_exit_room), CONNECT_ONE_SHOT)


func _finish_room_transition(entry_direction: String, next_room_id: String, completed_dungeon: bool) -> void:
	current_room_id = next_room_id
	var destination_room: Dictionary = dungeon_rooms[current_room_id]
	destination_room["visited"] = true
	dungeon_rooms[current_room_id] = destination_room
	current_room_index = clampi(int(destination_room.get("template", 0)), 0, ROOMS.size() - 1)
	_clear_reward_pickups()
	room_sprite.texture = load(str(ROOMS[current_room_index]["path"]))
	player.position = _entry_position(entry_direction)
	player.velocity = Vector2.ZERO
	_clear_geodudes()
	_spawn_room_entities()
	animation_name = "idle"
	player_sprite.play("idle")
	_update_health_bars()
	_update_inventory_hud()
	_update_map_panel()
	_save_dungeon_state()
	if completed_dungeon:
		_complete_dungeon()
	var zoom_scale := Vector2.ONE * ROOM_TRANSITION_ZOOM
	world_root.scale = zoom_scale
	world_root.position = VIEW_SIZE / 2.0 - player.position * ROOM_TRANSITION_ZOOM
	var zoom_out := create_tween().set_parallel(true)
	zoom_out.tween_property(world_root, "scale", Vector2.ONE, ROOM_TRANSITION_SECONDS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	zoom_out.tween_property(world_root, "position", Vector2.ZERO, ROOM_TRANSITION_SECONDS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	zoom_out.finished.connect(_complete_room_transition, CONNECT_ONE_SHOT)


func _complete_room_transition() -> void:
	world_root.scale = Vector2.ONE
	world_root.position = Vector2.ZERO
	room_transitioning = false


func _exit_position(direction: String) -> Vector2:
	match direction:
		"north": return Vector2(DOOR_CENTER_X, 0.0)
		"south": return Vector2(DOOR_CENTER_X, VIEW_SIZE.y)
		"west": return Vector2(0.0, DOOR_CENTER_Y)
		"east": return Vector2(VIEW_SIZE.x, DOOR_CENTER_Y)
	return VIEW_SIZE / 2.0


func _spawn_room_entities() -> void:
	_spawn_obstacles()
	_spawn_geodude()


func _opposite_direction(direction: String) -> String:
	match direction:
		"north": return "south"
		"south": return "north"
		"west": return "east"
		"east": return "west"
	return ""


func _entry_position(direction: String) -> Vector2:
	match direction:
		"north": return Vector2(DOOR_CENTER_X, 43.0)
		"south": return Vector2(DOOR_CENTER_X, VIEW_SIZE.y - 47.0)
		"west": return Vector2(48.0, DOOR_CENTER_Y)
		"east": return Vector2(VIEW_SIZE.x - 48.0, DOOR_CENTER_Y)
	return PLAYER_START


func _debug_level_up() -> void:
	player_level += 1
	experience_to_next_level *= 2
	_raise_active_geodudes(1)
	if level_up_sound_player:
		level_up_sound_player.play()
	var message := "PRUEBA: NIVEL %d" % player_level
	if player_level == 5:
		message += " · ESPECIAL DESBLOQUEADO"
	_show_reward_message(message)
	_update_inventory_hud()
	_save_dungeon_state()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			get_tree().quit()
		if event.is_action_pressed("debug_level_up") and game_started and not player_is_dead and not room_transitioning:
			_debug_level_up()
			get_viewport().set_input_as_handled()
		if event.is_action_pressed("show_map") and game_started and not room_transitioning:
			map_visible = not map_visible
			map_expanded = map_visible
			_update_map_panel()
			get_viewport().set_input_as_handled()
		if event.is_action_pressed("restart") and player_is_dead and _revive_count() == 0:
			_restart_game()
		get_viewport().set_input_as_handled()
	if event.is_action_pressed("restart") and game_won:
		_start_new_game()
		get_viewport().set_input_as_handled()


func _enter_tree() -> void:
	_add_key_action("move_up", KEY_W, KEY_UP)
	_add_key_action("move_down", KEY_S, KEY_DOWN)
	_add_key_action("move_left", KEY_A, KEY_LEFT)
	_add_key_action("move_right", KEY_D, KEY_RIGHT)
	_add_key_action("sprint", KEY_SHIFT)
	_add_key_action("attack", KEY_SPACE, KEY_J)
	_add_key_action("electric_attack", KEY_K)
	_add_key_action("dash", KEY_X)
	_add_key_action("restart", KEY_R)
	_add_key_action("show_map", KEY_M)
	_add_key_action("debug_level_up", KEY_N)


func _add_key_action(action: String, first_key: Key, second_key: Key = KEY_NONE) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var first := InputEventKey.new()
	first.physical_keycode = first_key
	InputMap.action_add_event(action, first)
	if second_key != KEY_NONE:
		var second := InputEventKey.new()
		second.physical_keycode = second_key
		InputMap.action_add_event(action, second)
