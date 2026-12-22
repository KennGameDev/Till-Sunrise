extends Control

var available_cards = [0, 1, 2, 3, 4, 5, 6, 7, 8]
var shown = []
var tweens = [null, null, null]
var player = null
var card_frames = [0, 1, 2, 3, 4, 5, 6, 8, 9]
var normal_scale = Vector2(1, 1)
var hover_scale = Vector2(1.1, 1.1)
@export var game_font : Font
@onready var buttons = [$Cards/Card1, $Cards/Card2, $Cards/Card3]


func _ready():
	hide()
	for i in range(buttons.size()):
		buttons[i].pressed.connect(on_card_pressed.bind(i))
		buttons[i].mouse_entered.connect(on_card_hover.bind(i))
		buttons[i].mouse_exited.connect(on_card_unhover.bind(i))
		make_badge(buttons[i])

func open():
	player = get_tree().get_first_node_in_group("player")

	var pool = []
	for id in available_cards:
		if player.card_levels[id] < player.max_levels[id]:
			pool.append(id)

	if pool.is_empty():
		return false

	pool.shuffle()
	shown = pool.slice(0, 3)

	for i in range(3):
		if i < shown.size():
			buttons[i].show()
			buttons[i].get_node("Sprite2D").frame = card_frames[shown[i]]
			var level = player.card_levels[shown[i]]
			var badge = buttons[i].get_node("LevelBadge")
			if level > 0:
				badge.text = "Lv " + str(level)
				badge.show()
			else:
				badge.hide()
			buttons[i].pivot_offset = buttons[i].custom_minimum_size / 2
			buttons[i].scale = normal_scale
		else:
			buttons[i].hide()

	show()
	get_tree().paused = true
	return true


func scale_card(i, target):
	if tweens[i] != null:
		tweens[i].kill()
	tweens[i] = create_tween()
	tweens[i].tween_property(buttons[i], "scale", target, 0.1)


func on_card_hover(i):
	scale_card(i, hover_scale)


func on_card_unhover(i):
	scale_card(i, normal_scale)


func on_card_pressed(i):
	Audio.play("card", 0.0)
	if tweens[i] != null:
		tweens[i].kill()
	buttons[i].scale = normal_scale
	player.apply_card(shown[i])
	hide()
	get_tree().paused = false
	player.card_menu_closed()

func make_badge(button):
	var badge = Label.new()
	badge.name = "LevelBadge"
	badge.size = Vector2(56, 32)
	badge.position = Vector2(button.custom_minimum_size.x - 44, -14)
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.add_theme_font_size_override("font_size", 20)
	badge.add_theme_font_override("font", game_font)

	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.2, 0.12, 0.1)
	style.border_color = Color(1, 0.9, 0.5)
	style.set_border_width_all(3)
	style.set_corner_radius_all(6)
	badge.add_theme_stylebox_override("normal", style)

	badge.hide()
	button.add_child(badge)
