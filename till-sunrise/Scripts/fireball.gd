extends Area2D

@export var speed = 150
@export var damage = 1

var direction = Vector2.RIGHT


func _ready():
	rotation = direction.angle()
	body_entered.connect(on_body_entered)
	await get_tree().create_timer(2.0).timeout
	queue_free()


func _physics_process(delta):
	position += direction * speed * delta


func on_body_entered(body):
	if body.is_in_group("zombie"):
		body.take_damage(damage)
		queue_free()
