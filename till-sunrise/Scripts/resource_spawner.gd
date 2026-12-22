extends Node2D

@export var tree_scene : PackedScene
@export var rock_scene : PackedScene
@export var resources_parent : Node2D
@export var first_spawn_day = 5
@export var min_distance = 1000.0
@export var max_distance = 1500.0
@export var trees_per_day = 6
@export var rocks_per_day = 4
@export var max_trees = 40
@export var max_rocks = 30

var base_position = Vector2.ZERO


func _ready():
	var player = get_tree().get_first_node_in_group("player")
	base_position = player.global_position

	if resources_parent == null:
		resources_parent = get_tree().current_scene

	var daynight = get_tree().get_first_node_in_group("daynight")
	daynight.day_started.connect(on_day_started)


func on_day_started(day):
	if day < first_spawn_day:
		return

	spawn_many(tree_scene, trees_per_day, max_trees, "tree")
	spawn_many(rock_scene, rocks_per_day, max_rocks, "rock")


func spawn_many(scene, amount, limit, group_name):
	var current = get_tree().get_nodes_in_group(group_name).size()
	var count = min(amount, limit - current)

	for i in range(count):
		var angle = randf() * TAU
		var distance = randf_range(min_distance, max_distance)
		var thing = scene.instantiate()
		resources_parent.add_child(thing)
		thing.global_position = base_position + Vector2.RIGHT.rotated(angle) * distance
