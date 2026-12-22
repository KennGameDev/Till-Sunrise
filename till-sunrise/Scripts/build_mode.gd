extends Node2D

@export var wall_scene : PackedScene
@export var wall_texture : Texture2D
@export var torch_scene : PackedScene
@export var torch_texture : Texture2D
@export var buildings_parent : Node2D
@export var reach = 80.0
@export var gate_scene : PackedScene
@export var gate_texture : Texture2D

const TILE = 16

var buildings = {}
var order = ["wall", "torch", "gate"]
var current = "wall"
var active = false
var ghost = null
var ghost_pos = Vector2.ZERO
var ghost_valid = false
var player = null
var hotbar = null
var daynight = null
var ui = null


func _ready():
	setup.call_deferred()


func setup():
	player = get_tree().get_first_node_in_group("player")
	hotbar = get_tree().get_first_node_in_group("hotbar")
	daynight = get_tree().get_first_node_in_group("daynight")
	ui = get_tree().get_first_node_in_group("ui")

	buildings = {
		"wall": {"scene": wall_scene, "texture": wall_texture, "cost": {"wood": 2}},
		"torch": {"scene": torch_scene, "texture": torch_texture, "cost": {"wood": 1, "stone": 1}},
		"gate": {"scene": gate_scene, "texture": gate_texture, "cost": {"wood": 3}},
	}

	ghost = Sprite2D.new()
	ghost.texture = buildings[current]["texture"]
	ghost.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ghost.z_index = 10
	ghost.visible = false
	add_child(ghost)

	if buildings_parent == null:
		buildings_parent = get_tree().current_scene

	daynight.night_started.connect(on_night_started)


func on_night_started(_night):
	set_active(false)


func cost_text(kind):
	var parts : PackedStringArray = []
	var cost = buildings[kind]["cost"]
	for item in cost:
		parts.append(str(cost[item]) + " " + item)
	return ", ".join(parts)


func building_info():
	return current.capitalize() + " (" + cost_text(current) + ")"


func set_active(value):
	if value and not daynight.is_day:
		ui.show_message("Build during the day")
		return

	active = value
	ghost.visible = value
	if value:
		ui.show_message(building_info() + "   Q: switch, B: exit")


func switch_building():
	var i = order.find(current)
	current = order[(i + 1) % order.size()]
	ghost.texture = buildings[current]["texture"]
	ui.show_message(building_info())


func _physics_process(_delta):
	if not active or player == null:
		return

	var mouse = get_global_mouse_position()
	var cell = Vector2(floor(mouse.x / TILE), floor(mouse.y / TILE))
	ghost_pos = (cell + Vector2(0.5, 0.5)) * TILE
	ghost.global_position = ghost_pos

	var in_reach = player.global_position.distance_to(ghost_pos) <= reach
	ghost_valid = in_reach and is_free(ghost_pos)

	if ghost_valid:
		ghost.modulate = Color(0.6, 1, 0.6, 0.65)
	else:
		ghost.modulate = Color(1, 0.4, 0.4, 0.65)


func is_free(center):
	for b in get_tree().get_nodes_in_group("building"):
		if b.global_position.distance_to(center) < 1.0:
			return false

	var shape = RectangleShape2D.new()
	shape.size = Vector2(12, 12)

	var query = PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0, center)
	query.collision_mask = 0xFFFFFFFF

	var hits = get_world_2d().direct_space_state.intersect_shape(query, 1)
	return hits.is_empty()


func _unhandled_input(event):
	if player == null:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_B:
			set_active(not active)
		elif event.keycode == KEY_ESCAPE and active:
			set_active(false)
		elif event.keycode == KEY_Q and active:
			switch_building()

	if not active:
		return

	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			place()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			remove()


func place():
	if not ghost_valid:
		ui.show_message("Can't build there")
		return

	var cost = buildings[current]["cost"]

	for item in cost:
		if hotbar.count_item(item) < cost[item]:
			ui.show_message("Need " + cost_text(current))
			return

	for item in cost:
		hotbar.remove_item(item, cost[item])
		Audio.play("build")

	var thing = buildings[current]["scene"].instantiate()
	buildings_parent.add_child(thing)
	thing.global_position = ghost_pos
	thing.set_meta("kind", current)


func remove():
	for b in get_tree().get_nodes_in_group("building"):
		var close = b.global_position.distance_to(ghost_pos) < 1.0
		if close and player.global_position.distance_to(b.global_position) <= reach:
			var cost = buildings[b.get_meta("kind", "wall")]["cost"]
			b.queue_free()
			for item in cost:
				hotbar.add_item(item, cost[item])
			return
