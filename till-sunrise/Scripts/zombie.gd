extends CharacterBody2D

@export var speed = 10
@export var health_per_night = 1.0
@onready var anim = $AnimatedSprite2D
@export var gem_scene : PackedScene
@export var damage = 1
@export var attack_range = 15
var gem_value = 1
var base_color = Color(1, 1, 1)

var player = null
var health = 3
var attack_cooldown = 0.0
var wall_cooldown = 0.0

func _ready():
	player = get_tree().get_first_node_in_group("player")

func take_damage(amount):
	Audio.play("hit", 0.15, -8)
	health -= amount
	if health <= 0:
		Audio.play("zombie_die", 0.1, -4)
		drop_gem()
		queue_free()
		return

	anim.modulate = Color(3, 3, 3)
	var tween = create_tween()
	tween.tween_property(anim, "modulate", base_color, 0.1)


func drop_gem():
	var count = 1
	if player != null and randf() < player.get_lucky_chance():
		count = 2

	for i in range(count):
		var gem = gem_scene.instantiate()
		gem.amount = gem_value
		get_tree().current_scene.add_child(gem)
		gem.global_position = global_position + Vector2(randf_range(-6, 6), randf_range(-6, 6))

func setup(night):
	health = 3 + int((night - 1) * health_per_night)
	speed = min(speed + 3 * (night - 1), 65)
	damage = 1 + int((night - 1) / 5.0)
	gem_value = 1 + int((night - 1) / 3.0)

	var tint = min(0.1 * (night - 1), 0.6)
	base_color = Color(1, 1 - tint, 1 - tint)
	anim.modulate = base_color


func _physics_process(_delta):
	if player == null:
		return

	var direction = (player.global_position - global_position).normalized()

	velocity = direction * speed
	move_and_slide()
	wall_cooldown -= _delta

	if wall_cooldown <= 0:
		for i in range(get_slide_collision_count()):
			var hit = get_slide_collision(i)
			var thing = hit.get_collider()

			if thing != null and thing.is_in_group("building") and hit.get_normal().dot(direction) < -0.4:
				thing.take_damage(damage)
				wall_cooldown = 1.0
				break
	attack_cooldown -= _delta

	if global_position.distance_to(player.global_position) < attack_range and attack_cooldown <= 0:
		player.take_damage(damage)
		attack_cooldown = 1.0

	if abs(direction.x) > abs(direction.y):
		if direction.x > 0:
			anim.flip_h = false
		else:
			anim.flip_h = true
		anim.play("walking_side")
	elif direction.y > 0:
		anim.flip_h = false
		anim.play("walking_down")
	else:
		anim.flip_h = false
		anim.play("walking_up")
