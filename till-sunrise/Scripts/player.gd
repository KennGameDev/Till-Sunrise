extends CharacterBody2D

@export var speed = 80
@onready var anim = $AnimatedSprite2D
@onready var held_item = $HeldItem
@export var fireball_scene : PackedScene
@onready var shoot_timer = $ShootTimer
@onready var ui = get_tree().get_first_node_in_group("ui")

var dead = false
var facing = "down"
var current_exp = 0
var exp_needed = 3
var level = 1
var max_health = 5
var health = 5
var invincible = false
var pending_cards = 0
var menu_open = false

enum Card { FASTER_CASTING, STRONGER_FIREBALL, FAST_FIREBALL, TRIPLE_SHOT, HEALING, SWIFT_BOOST, TOUGH_SKIN, GEM_MAGNET, LUCKY_GEMS }

var card_levels = [0, 0, 0, 0, 0, 0, 0, 0, 0]
var max_levels = [5, 9, 3, 1, 10, 5, 10, 6, 3]

var base_fire_delay = 1.0
var base_fireball_speed = 150.0
var fireball_damage = 1
var fireball_speed = 150.0
var triple_shot = false
@onready var base_speed = speed
var heal_timer = Timer.new()
var pickup_range = 6

@onready var tool_item = $ToolItem
@onready var tool_sprite = $ToolItem/ToolSprite
@export var axe_held : Texture2D
@export var pickaxe_held : Texture2D

var tool_side = 1
var tool_behind = false
var tool_tween = null
var hotbar = null
var daynight = null
var move_direction = Vector2.ZERO
var gather_target = null
var gather_time = 0.0
var hit_delay = 0.6

func _physics_process(_delta):
	var direction = Vector2.ZERO

	if Input.is_action_pressed("move_right"):
		direction.x = 1
	if Input.is_action_pressed("move_left"):
		direction.x = -1
	if Input.is_action_pressed("move_down"):
		direction.y = 1
	if Input.is_action_pressed("move_up"):
		direction.y = -1

	direction = direction.normalized()
	move_direction = direction

	velocity = direction * speed
	move_and_slide()

	if direction == Vector2.ZERO:
		anim.play("idle_" + facing)
	else:
		if direction.x > 0:
			facing = "side"
			anim.flip_h = false
			tool_side = 1
		elif direction.x < 0:
			facing = "side"
			anim.flip_h = true
			tool_side = -1
		elif direction.y > 0:
			facing = "down"
		elif direction.y < 0:
			facing = "up"

		anim.play("walking_" + facing)
	update_tool()
	update_gather(_delta)



func _process(_delta):
	var target = get_nearest_zombie()

	if target != null:
		var aim = (target.global_position - global_position).angle()
		held_item.rotation = aim
		held_item.scale.y = -1 if abs(aim) > PI / 2 else 1


func get_nearest_zombie():
	var nearest = null
	var best_distance = 99999.0

	for zombie in get_tree().get_nodes_in_group("zombie"):
		var distance = global_position.distance_to(zombie.global_position)
		if distance < best_distance:
			best_distance = distance
			nearest = zombie

	return nearest


func _ready():
	shoot_timer.timeout.connect(shoot)
	ui.update_exp(current_exp, exp_needed)
	ui.update_health.call_deferred(health, max_health)
	heal_timer.wait_time = 30
	heal_timer.timeout.connect(on_heal_tick)
	add_child(heal_timer)
	setup_tools.call_deferred()

func shoot():
	var target = get_nearest_zombie()
	if target == null:
		return
	Audio.play("shoot", 0.08, -6)

	var aim = (target.global_position - held_item.global_position).normalized()

	if triple_shot:
		fire_fireball(aim.rotated(deg_to_rad(-15)))
		fire_fireball(aim)
		fire_fireball(aim.rotated(deg_to_rad(15)))
	else:
		fire_fireball(aim)

func fire_fireball(direction):
	var fireball = fireball_scene.instantiate()
	fireball.direction = direction
	fireball.damage = fireball_damage
	fireball.speed = fireball_speed
	get_tree().current_scene.add_child(fireball)
	fireball.global_position = held_item.global_position


func add_exp(amount):
	current_exp += amount
	var gained = 0

	while current_exp >= exp_needed:
		current_exp -= exp_needed
		level += 1
		exp_needed += 3
		gained += 1

	ui.update_exp(current_exp, exp_needed)

	if gained > 0:
		Audio.play("level_up", 0.0)
		ui.update_level(level)
		ui.show_level_up()
		flash()
		pending_cards += gained

		if not menu_open:
			menu_open = true
			await get_tree().create_timer(0.4).timeout
			show_next_cards()

func show_next_cards():
	if pending_cards <= 0:
		menu_open = false
		return

	pending_cards -= 1
	var opened = ui.show_cards()

	if not opened:
		pending_cards = 0
		menu_open = false

func card_menu_closed():
	if pending_cards > 0:
		await get_tree().create_timer(0.3).timeout
		show_next_cards()
	else:
		menu_open = false


func flash():
	anim.modulate = Color(3, 3, 3)
	var tween = create_tween()
	tween.tween_property(anim, "modulate", Color(1, 1, 1), 0.4)


func take_damage(amount):
	if invincible or dead:
		return

	health -= amount
	ui.update_health(health, max_health)
	Audio.play("hurt", 0.05)

	if health <= 0:
		die()
		return

	invincible = true
	hurt_flash()
	await get_tree().create_timer(0.6).timeout
	invincible = false


func hurt_flash():
	anim.modulate = Color(1, 0.3, 0.3)
	var tween = create_tween()
	tween.tween_property(anim, "modulate", Color(1, 1, 1), 0.4)


func die():
	Audio.play("game_over", 0.0)
	dead = true
	set_physics_process(false)
	shoot_timer.stop()
	heal_timer.stop()
	anim.modulate = Color(1, 0.3, 0.3)

	await get_tree().create_timer(0.8).timeout

	@warning_ignore("shadowed_variable")
	var daynight = get_tree().get_first_node_in_group("daynight")
	ui.show_game_over(daynight.get_title(), level)

func apply_card(id):
	card_levels[id] += 1
	@warning_ignore("shadowed_variable")
	var level = card_levels[id]

	match id:
		Card.FASTER_CASTING:
			shoot_timer.wait_time = base_fire_delay * pow(0.8, level)
		Card.STRONGER_FIREBALL:
			fireball_damage = 1 + level
		Card.FAST_FIREBALL:
			fireball_speed = base_fireball_speed * (1 + 0.3 * level)
		Card.TRIPLE_SHOT:
			triple_shot = true
		Card.HEALING:
			if level == 1:
				heal_timer.start()
		Card.SWIFT_BOOST:
			speed = base_speed * (1 + 0.1 * level)
		Card.TOUGH_SKIN:
			max_health += 2
			heal(2)
		Card.GEM_MAGNET:
			pickup_range = 6 + 20 * level
		Card.LUCKY_GEMS:
			pass

func heal(amount):
	health = min(health + amount, max_health)
	ui.update_health(health, max_health)


func on_heal_tick():
	heal(card_levels[Card.HEALING])


func get_lucky_chance():
	return card_levels[Card.LUCKY_GEMS] * 0.2

func setup_tools():
	hotbar = get_tree().get_first_node_in_group("hotbar")
	daynight = get_tree().get_first_node_in_group("daynight")
	hotbar.selected_changed.connect(on_selected_changed)
	daynight.day_started.connect(on_time_changed)
	daynight.night_started.connect(on_time_changed)
	refresh_held()


func on_selected_changed(_item_id):
	refresh_held()


func on_time_changed(_number):
	refresh_held()


func refresh_held():
	var tool_id = hotbar.get_selected_id()
	var is_tool = tool_id == "axe" or tool_id == "pickaxe"

	held_item.visible = not daynight.is_day
	tool_item.visible = daynight.is_day and is_tool

	if tool_id == "axe":
		tool_sprite.texture = axe_held
	elif tool_id == "pickaxe":
		tool_sprite.texture = pickaxe_held


func update_tool():
	tool_item.position = Vector2(4 * tool_side, 3)
	tool_sprite.flip_h = tool_side < 0
	tool_sprite.position = Vector2(3 * tool_side, -3)

	var behind = facing == "up"
	if behind != tool_behind:
		tool_behind = behind
		if behind:
			move_child(tool_item, 0)
		else:
			move_child(tool_item, get_child_count() - 1)


func swing_tool():
	if tool_tween != null:
		tool_tween.kill()
	tool_item.rotation = 0
	tool_tween = create_tween()
	tool_tween.tween_property(tool_item, "rotation", deg_to_rad(70) * tool_side, 0.1)
	tool_tween.tween_property(tool_item, "rotation", 0.0, 0.15)

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		start_gather()


func tool_name(id):
	if id == "axe":
		return "an axe"
	return "a pickaxe"


func get_nearest_resource():
	var nearest = null
	var best = 28.0
	for r in get_tree().get_nodes_in_group("resource"):
		var distance = global_position.distance_to(r.global_position)
		if distance < best:
			best = distance
			nearest = r
	return nearest


func start_gather():
	if gather_target != null or dead or not daynight.is_day:
		return

	var target = get_nearest_resource()
	if target == null:
		ui.show_message("Nothing to gather here")
		return

	if hotbar.get_selected_id() != target.tool_needed:
		ui.show_message("Need " + tool_name(target.tool_needed))
		return

	gather_target = target
	gather_time = 0.3
	tool_side = 1 if target.global_position.x > global_position.x else -1


func cancel_gather():
	gather_target = null


func update_gather(delta):
	if gather_target == null:
		return

	if move_direction != Vector2.ZERO or not is_instance_valid(gather_target) or not daynight.is_day:
		cancel_gather()
		return

	if hotbar.get_selected_id() != gather_target.tool_needed:
		cancel_gather()
		return

	gather_time += delta
	if gather_time >= hit_delay:
		gather_time = 0.0
		swing_tool()
		Audio.play("chop" if gather_target.item_id == "wood" else "mine")
		if gather_target.hit():
			finish_gather()
			Audio.play("gem", 0.0)


func finish_gather():
	var item = gather_target.item_id
	var amount = gather_target.drop_amount
	gather_target.queue_free()
	gather_target = null

	var left = hotbar.add_item(item, amount)
	if left > 0:
		ui.show_message("Hotbar full")
	else:
		ui.show_message("+" + str(amount) + " " + item)
