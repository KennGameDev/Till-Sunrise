extends Node2D

@export var sheet : Texture2D
@export var light_energy = 0.8
@export var light_scale = 1.4
@export var crowd_radius = 80.0
@export var crowd_penalty = 0.5

var level = 0.0
var flicker_time = 0.0
var flicker_offset = 0.0
var light = null
var tween = null
var check_time = 0.0
var crowd = 1.0
var target_crowd = 1.0

@onready var sprite = $AnimatedSprite2D


func _ready():
	add_to_group("building")
	add_to_group("torch")
	flicker_offset = randf() * 10.0

	build_frames()
	build_light()

	var daynight = get_tree().get_first_node_in_group("daynight")
	daynight.night_started.connect(on_night_started)
	daynight.day_started.connect(on_day_started)

	if daynight.is_day:
		level = 0.0
	else:
		level = light_energy


func build_frames():
	var frames = SpriteFrames.new()
	frames.set_animation_speed("default", 5)
	frames.set_animation_loop("default", true)

	for i in range(2):
		var atlas = AtlasTexture.new()
		atlas.atlas = sheet
		atlas.region = Rect2(i * 16, 0, 16, 16)
		frames.add_frame("default", atlas)

	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.sprite_frames = frames
	sprite.play("default")


func build_light():
	var gradient = Gradient.new()
	gradient.set_color(0, Color(1, 1, 1, 1))
	gradient.set_color(1, Color(1, 1, 1, 0))

	var texture = GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	texture.width = 128
	texture.height = 128

	light = PointLight2D.new()
	light.texture = texture
	light.texture_scale = light_scale
	light.color = Color(1.0, 0.75, 0.4)
	light.position = Vector2(0, -3)
	light.energy = level
	add_child(light)


func fade_light(target):
	if tween != null:
		tween.kill()
	tween = create_tween()
	tween.tween_property(self, "level", target, 3.0)


func on_night_started(_night):
	fade_light(light_energy)


func on_day_started(_day):
	fade_light(0.0)


func _process(delta):
	flicker_time += delta
	check_time += delta

	if check_time >= 0.5:
		check_time = 0.0
		count_neighbors()

	crowd = lerp(crowd, target_crowd, delta * 4.0)

	var flicker = 1.0 + 0.08 * sin(flicker_time * 9.0 + flicker_offset) + 0.04 * sin(flicker_time * 23.0 + flicker_offset)
	light.energy = level * flicker * crowd


func count_neighbors():
	var near = 0
	for other in get_tree().get_nodes_in_group("torch"):
		if other != self and other.global_position.distance_to(global_position) < crowd_radius:
			near += 1
	target_crowd = 1.0 / (1.0 + crowd_penalty * near)
