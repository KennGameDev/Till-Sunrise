extends Node2D

@export var zombie_scene : PackedScene
@export var zombies_parent : Node2D
@export var spawn_distance = 220

@onready var timer = $Timer

var player = null
var current_night = 1

func _ready():
	player = get_tree().get_first_node_in_group("player")
	timer.timeout.connect(spawn_zombie)

	var daynight = get_tree().get_first_node_in_group("daynight")
	daynight.night_started.connect(on_night_started)
	daynight.day_started.connect(on_day_started)


func on_night_started(night):
	current_night = night
	timer.wait_time = max(0.4, 2.0 - 0.1 * (night - 1))
	timer.start()


func on_day_started(_day):
	timer.stop()

func spawn_zombie():
	if player == null:
		return

	var angle = randf() * TAU
	var offset = Vector2.RIGHT.rotated(angle) * spawn_distance

	var zombie = zombie_scene.instantiate()
	zombies_parent.add_child(zombie)
	zombie.setup(current_night)
	zombie.global_position = player.global_position + offset
