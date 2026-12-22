extends Control

@export var day_radius = 1600.0
@export var night_radius = 250.0
@export var big_scale = 2.4

var world_radius = 1600.0
var player = null
var big = false
var radius_tween = null
var scale_tween = null


func _ready():
	player = get_tree().get_first_node_in_group("player")
	pivot_offset = Vector2(size.x, 0)
	world_radius = day_radius

	var daynight = get_tree().get_first_node_in_group("daynight")
	daynight.day_started.connect(on_day_started)
	daynight.night_started.connect(on_night_started)


func on_day_started(_day):
	change_radius(day_radius)


func on_night_started(_night):
	change_radius(night_radius)


func change_radius(target):
	if radius_tween != null:
		radius_tween.kill()
	radius_tween = create_tween()
	radius_tween.tween_property(self, "world_radius", target, 1.0)


func _unhandled_input(event):
	if get_tree().paused:
		return

	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		big = not big
		var target = Vector2(big_scale, big_scale) if big else Vector2(1, 1)
		if scale_tween != null:
			scale_tween.kill()
		scale_tween = create_tween()
		scale_tween.tween_property(self, "scale", target, 0.15)


func _process(_delta):
	queue_redraw()


func _draw():
	var center = size / 2
	var map_radius = size.x / 2
	var zoom = map_radius / world_radius

	draw_circle(center, map_radius, Color(0, 0, 0, 0.55))

	if player == null:
		return

	for gem in get_tree().get_nodes_in_group("gem"):
		draw_dot(gem, Color(0.3, 1, 0.5), 1.5, center, zoom, map_radius)

	for tree in get_tree().get_nodes_in_group("tree"):
		draw_dot(tree, Color(0.6, 0.4, 0.2), 2.0, center, zoom, map_radius)

	for rock in get_tree().get_nodes_in_group("rock"):
		draw_dot(rock, Color(0.7, 0.7, 0.8), 2.0, center, zoom, map_radius)

	for zombie in get_tree().get_nodes_in_group("zombie"):
		draw_dot(zombie, Color(1, 0.25, 0.25), 2.0, center, zoom, map_radius)

	draw_circle(center, 2.5, Color(1, 1, 1))
	draw_arc(center, map_radius, 0, TAU, 48, Color(1, 0.9, 0.6), 2.0)


func draw_dot(node, color, radius, center, zoom, map_radius):
	var offset = (node.global_position - player.global_position) * zoom
	if offset.length() > map_radius - 2:
		return
	draw_circle(center + offset, radius, color)
