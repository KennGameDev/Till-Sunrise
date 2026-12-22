extends StaticBody2D

@export var item_id = "wood"
@export var tool_needed = "axe"
@export var hits_needed = 3
@export var drop_amount = 3
@export var group_name = "tree"

var hits = 0
var rest_x = 0.0

@onready var sprite = $Sprite2D


func _ready():
	add_to_group("resource")
	add_to_group(group_name)
	rest_x = sprite.position.x


func hit() -> bool:
	hits += 1
	shake()
	return hits >= hits_needed


func shake():
	var tween = create_tween()
	tween.tween_property(sprite, "position:x", rest_x + 1.5, 0.04)
	tween.tween_property(sprite, "position:x", rest_x - 1.5, 0.04)
	tween.tween_property(sprite, "position:x", rest_x, 0.04)
