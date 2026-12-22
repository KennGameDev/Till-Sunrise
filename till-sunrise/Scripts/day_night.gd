extends CanvasModulate

signal day_started(day)
signal night_started(night)

@export var day_length = 60.0
@export var night_length = 45.0
@export var transition_time = 4.0
@export var day_color = Color(1, 1, 1)
@export var night_color = Color(0.3, 0.35, 0.6)

var is_day = true
var day_number = 1
var night_number = 0
var time_left = 0.0
var last_seconds = -1
var tween = null
var ui = null


func _ready():
	ui = get_tree().get_first_node_in_group("ui")
	color = day_color
	time_left = day_length
	start_day.call_deferred()


func _process(delta):
	time_left -= delta
	update_clock()

	if time_left <= 0:
		if is_day:
			start_night()
		else:
			day_number += 1
			start_day()


func start_day():
	is_day = true
	time_left = day_length
	last_seconds = -1
	fade_to(day_color)
	ui.set_time_icon(true)

	for zombie in get_tree().get_nodes_in_group("zombie"):
		zombie.queue_free()

	day_started.emit(day_number)


func start_night():
	is_day = false
	night_number += 1
	time_left = night_length
	last_seconds = -1
	fade_to(night_color)
	ui.set_time_icon(false)
	night_started.emit(night_number)


func fade_to(target):
	if tween != null:
		tween.kill()
	tween = create_tween()
	tween.tween_property(self, "color", target, transition_time)


func update_clock():
	var seconds = int(ceil(time_left))
	if seconds == last_seconds:
		return
	last_seconds = seconds

	var title = ""
	if is_day:
		title = "Day " + str(day_number)
	else:
		title = "Night " + str(night_number)

	ui.set_time_text(title + "  " + str(seconds))

func get_title():
	if is_day:
		return "Day " + str(day_number)
	return "Night " + str(night_number)
