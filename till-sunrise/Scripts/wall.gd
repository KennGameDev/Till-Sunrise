extends StaticBody2D

@export var max_health = 10
@export var let_player_pass = false

var health = 10
var base_color = Color(1, 1, 1)

@onready var sprite = $Sprite2D


func _ready():
	add_to_group("building")
	health = max_health

	if let_player_pass:
		var player = get_tree().get_first_node_in_group("player")
		add_collision_exception_with(player)
		player.add_collision_exception_with(self)


func take_damage(amount):
	health -= amount
	if health <= 0:
		Audio.play("wall_break")
		queue_free()
		return

	var t = float(health) / max_health
	base_color = Color(1, 0.55 + 0.45 * t, 0.55 + 0.45 * t)
	sprite.modulate = Color(2, 2, 2)

	var tween = create_tween()
	tween.tween_property(sprite, "modulate", base_color, 0.15)
