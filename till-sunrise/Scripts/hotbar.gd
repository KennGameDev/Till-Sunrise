extends HBoxContainer

signal selected_changed(item_id)

@export var slot_texture : Texture2D
@export var slot_selected_texture : Texture2D
@export var axe_icon : Texture2D
@export var pickaxe_icon : Texture2D
@export var wood_icon : Texture2D
@export var stone_icon : Texture2D

const SLOT_COUNT = 6
const MAX_STACK = 99

var icons = {}
var slots = []
var slot_nodes = []
var selected = 0


func _ready():
	add_to_group("hotbar")
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BEGIN
	offset_top = -16
	offset_bottom = -16

	icons = {"axe": axe_icon, "pickaxe": pickaxe_icon, "wood": wood_icon, "stone": stone_icon}

	for i in range(SLOT_COUNT):
		slots.append({"id": "", "count": 0})
		slot_nodes.append(make_slot(i))

	slots[0] = {"id": "axe", "count": 1}
	slots[1] = {"id": "pickaxe", "count": 1}
	refresh()

	var daynight = get_tree().get_first_node_in_group("daynight")
	daynight.day_started.connect(on_day_started)
	daynight.night_started.connect(on_night_started)


func make_slot(index):
	var slot = TextureRect.new()
	slot.custom_minimum_size = Vector2(72, 72)
	slot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	slot.stretch_mode = TextureRect.STRETCH_SCALE
	slot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(slot)

	var icon = TextureRect.new()
	icon.name = "Icon"
	icon.position = Vector2(12, 12)
	icon.size = Vector2(48, 48)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_SCALE
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(icon)

	var count = Label.new()
	count.name = "Count"
	count.position = Vector2(30, 46)
	count.size = Vector2(38, 24)
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	count.add_theme_font_size_override("font_size", 20)
	count.add_theme_constant_override("outline_size", 6)
	count.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	count.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(count)

	var key = Label.new()
	key.text = str(index + 1)
	key.position = Vector2(6, 2)
	key.modulate = Color(1, 1, 1, 0.7)
	key.add_theme_font_size_override("font_size", 16)
	key.add_theme_constant_override("outline_size", 5)
	key.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	key.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(key)

	return slot


func max_stack(id):
	if id == "axe" or id == "pickaxe":
		return 1
	return MAX_STACK


func refresh():
	for i in range(SLOT_COUNT):
		var node = slot_nodes[i]
		var slot = slots[i]
		node.texture = slot_selected_texture if i == selected else slot_texture

		if slot["id"] == "":
			node.get_node("Icon").texture = null
			node.get_node("Count").text = ""
		else:
			node.get_node("Icon").texture = icons[slot["id"]]
			if max_stack(slot["id"]) > 1:
				node.get_node("Count").text = str(slot["count"])
			else:
				node.get_node("Count").text = ""


func get_selected_id():
	return slots[selected]["id"]


func select(index):
	index = wrapi(index, 0, SLOT_COUNT)
	if index == selected:
		return
	selected = index
	refresh()
	selected_changed.emit(get_selected_id())


func add_item(id, amount):
	var before = get_selected_id()

	for slot in slots:
		if amount > 0 and slot["id"] == id and slot["count"] < max_stack(id):
			var put = min(max_stack(id) - slot["count"], amount)
			slot["count"] += put
			amount -= put

	for slot in slots:
		if amount > 0 and slot["id"] == "":
			var put = min(max_stack(id), amount)
			slot["id"] = id
			slot["count"] = put
			amount -= put

	refresh()
	if get_selected_id() != before:
		selected_changed.emit(get_selected_id())
	return amount


func on_day_started(_day):
	show()


func on_night_started(_night):
	hide()


func _unhandled_input(event):
	if not visible or get_tree().paused:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		var index = event.keycode - KEY_1
		if index >= 0 and index < SLOT_COUNT:
			select(index)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			select(selected - 1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			select(selected + 1)

func count_item(id):
	var total = 0
	for slot in slots:
		if slot["id"] == id:
			total += slot["count"]
	return total


func remove_item(id, amount):
	var before = get_selected_id()

	for slot in slots:
		if amount > 0 and slot["id"] == id:
			var take = min(slot["count"], amount)
			slot["count"] -= take
			amount -= take
			if slot["count"] == 0:
				slot["id"] = ""

	refresh()
	if get_selected_id() != before:
		selected_changed.emit(get_selected_id())
