extends CanvasLayer

@onready var exp_bar = $ExpBar
@onready var level_label = $Level
@onready var level_up_label = $LevelUp
@onready var exp_text = $ExpBar/ExpText
@onready var health_bar = $HealthBar
@onready var health_text = $HealthBar/HealthText
@export var sun_texture : Texture2D
@export var moon_texture : Texture2D

@onready var time_icon = $TimeIcon
var label_start_y = 0.0
var message_label = null
var message_tween = null

func _ready():
	label_start_y = level_up_label.position.y


func update_exp(current, needed):
	exp_bar.max_value = needed
	exp_text.text = str(current) + "/" + str(needed)
	var tween = create_tween()
	tween.tween_property(exp_bar, "value", current, 0.2)

func update_health(current, maximum):
	health_bar.max_value = maximum
	health_bar.value = current
	health_text.text = str(current) + "/" + str(maximum)

func update_level(level):
	level_label.text = "Lv." + str(level)

func show_cards():
	return $CardMenu.open()

func show_level_up():
	level_up_label.visible = true
	level_up_label.modulate.a = 1.0
	level_up_label.position.y = label_start_y

	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(level_up_label, "position:y", label_start_y - 40, 1.0)
	tween.tween_property(level_up_label, "modulate:a", 0.0, 1.0)
	tween.chain().tween_callback(level_up_label.hide)

func set_time_icon(is_day):
	if is_day:
		time_icon.texture = sun_texture
	else:
		time_icon.texture = moon_texture

func set_time_text(text):
	$TimeLabel.text = text

func show_game_over(when, level):
	$GameOver.open(when, level)

func show_message(text):
	if message_label == null:
		message_label = Label.new()
		message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		message_label.add_theme_font_size_override("font_size", 28)
		message_label.add_theme_constant_override("outline_size", 8)
		message_label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
		message_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(message_label)

	var screen = get_viewport().get_visible_rect().size
	message_label.text = text
	message_label.size = Vector2(600, 40)
	message_label.position = Vector2((screen.x - 600) / 2, screen.y - 190)
	message_label.modulate.a = 1.0

	if message_tween != null:
		message_tween.kill()
	message_tween = create_tween()
	message_tween.tween_interval(0.8)
	message_tween.tween_property(message_label, "modulate:a", 0.0, 0.4)
