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

var player: CharacterBody2D
var player_sprite: AnimatedSprite2D
var world_root: Node2D
var frames: SpriteFrames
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
var room_transitioning := false
var rng := RandomNumberGenerator.new()

const ROOM_TRANSITION_ZOOM := 1.55
const ROOM_TRANSITION_SECONDS := 0.22


func _ready() -> void:
	rng.randomize()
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


func _physics_process(delta: float) -> void:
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
		_try_electric_attack()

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
	var exits: Array = ROOMS[current_room_index]["exits"]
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
	player_sprite.flip_h = facing_left

	if animation_name != "attack":
		var next_animation := "run" if sprinting or dash_timer > 0.0 else "walk" if direction.length_squared() > 0.0 else "idle"
		if next_animation != animation_name:
			animation_name = next_animation
			player_sprite.play(animation_name)
	_update_energy_hud()
	_update_geodude(delta)


func _build_player() -> void:
	pikachu_texture = load("res://assets/pikachu_sheet.png") as Texture2D
	if pikachu_texture == null:
		push_error("No se encontró assets/pikachu_sheet.png")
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
	_add_atlas_frame(pikachu_texture, IDLE_RECT, "idle")
	for frame_rect in WALK_RECTS:
		_add_atlas_frame(pikachu_texture, frame_rect, "walk")
	for frame_rect in RUN_RECTS:
		_add_atlas_frame(pikachu_texture, frame_rect, "run")
	for frame_rect in ATTACK_RECTS:
		_add_atlas_frame(pikachu_texture, frame_rect, "attack")

	player = CharacterBody2D.new()
	player.name = "Pikachu"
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
	player_sprite.scale = Vector2(0.7, 0.7)
	player_sprite.z_index = 2
	player.add_child(player_sprite)
	player_sprite.animation = "idle"
	player_sprite.play()
	world_root.add_child(player)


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
	_update_health_bars()
	_update_inventory_hud()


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
		player_health_label.text = "VIDA %d/%d" % [int(player_health), int(PLAYER_MAX_HEALTH)]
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
	var enemy_count := _enemy_count_for_level()
	var spawn_positions: Array[Vector2] = []
	var level_strength := minf(1.5, 1.0 + 0.035 * float(player_level - 1))
	var enemy_max_health := int(round(GEODUDE_MAX_HEALTH * level_strength))
	var enemy_attack_damage := GEODUDE_ATTACK_DAMAGE * minf(1.4, 1.0 + 0.025 * float(player_level - 1))
	for enemy_index in range(enemy_count):
		var candidate := _find_geodude_spawn(spawn_positions, enemy_index)
		spawn_positions.append(candidate)
		_create_geodude(candidate, enemy_index, enemy_max_health, enemy_attack_damage)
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


func _create_geodude(candidate: Vector2, index: int, max_health: int, attack_damage: float) -> void:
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
	enemy_container.add_child(enemy)
	geodudes.append({
		"body": enemy,
		"sprite": sprite,
		"vision": vision_cone,
		"health": max_health,
		"max_health": max_health,
		"damage": attack_damage,
		"attack_cooldown": rng.randf_range(0.45, 0.9),
		"attack_timer": 0.0,
		"facing": facing,
		"patrol_direction": facing,
		"patrol_timer": rng.randf_range(0.3, 0.8),
	})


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
	ray_sprite.texture = _atlas_texture(pikachu_texture, LIGHTNING_RECT)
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
			_award_geodude_rewards(enemy.position)
			enemy.queue_free()
			geodudes.remove_at(index)
		else:
			geodudes[index] = state
		break
	_update_health_bars()


func _damage_player(amount: float) -> void:
	if player_is_dead:
		return
	player_health = maxf(0.0, player_health - amount)
	_update_health_bars()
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
	if player_level > previous_level and level_up_sound_player:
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


func _change_room(exit_direction: String) -> void:
	if room_transitioning:
		return
	var entry_direction := _opposite_direction(exit_direction)
	var candidates: Array[int] = []
	for room_index in range(ROOMS.size()):
		if room_index != current_room_index and ROOMS[room_index]["exits"].has(entry_direction):
			candidates.append(room_index)
	if candidates.is_empty():
		push_warning("No hay una sala conectada por la salida: " + exit_direction)
		return
	var next_room_index: int = candidates[rng.randi_range(0, candidates.size() - 1)]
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
	zoom_in.finished.connect(_finish_room_transition.bind(entry_direction, next_room_index), CONNECT_ONE_SHOT)


func _finish_room_transition(entry_direction: String, next_room_index: int) -> void:
	current_room_index = next_room_index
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


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			get_tree().quit()
		if event.is_action_pressed("restart") and player_is_dead and _revive_count() == 0:
			_restart_game()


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
