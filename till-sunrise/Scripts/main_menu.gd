extends Control


func _ready():
	$Box/Start.pressed.connect(on_start)
	$Box/Quit.pressed.connect(on_quit)


func on_start():
	get_tree().change_scene_to_file("res://Scenes/game.tscn")


func on_quit():
	get_tree().quit()
