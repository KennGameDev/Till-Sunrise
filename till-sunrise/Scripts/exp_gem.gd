extends Area2D

@export var amount = 1
@export var fly_speed = 200

var player = null
var flying = false


func _ready():
	player = get_tree().get_first_node_in_group("player")
	body_entered.connect(on_body_entered)


func _physics_process(delta):
	if player == null:
		return

	var distance = global_position.distance_to(player.global_position)
	if distance <= player.pickup_range:
		flying = true

	if flying:
		global_position = global_position.move_toward(player.global_position, fly_speed * delta)


func on_body_entered(body):
	if body.is_in_group("player"):
		body.add_exp(amount)
		Audio.play("gem", 0.1, -6)
		queue_free()
