extends Control

@onready var info = $Box/Info


func _ready():
	hide()
	$Box/TryAgain.pressed.connect(on_try_again)
	$Box/Quit.pressed.connect(on_quit)


func open(when, level):
	info.text = "You died on " + when + "\nLevel " + str(level)
	show()
	get_tree().paused = true


func on_try_again():
	get_tree().paused = false
	get_tree().reload_current_scene()


func on_quit():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")
