extends Node

const POOL_SIZE = 12
const NAMES = ["shoot", "hit", "zombie_die", "gem", "level_up", "card", "hover", "hurt", "game_over", "heal", "chop", "mine", "pickup", "build", "remove", "error", "wall_hit", "wall_break", "day", "night"]

var sounds = {}
var players = []
var next = 0


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS

	for n in NAMES:
		for ext in ["wav", "ogg", "mp3"]:
			var path = "res://sounds/" + n + "." + ext
			if ResourceLoader.exists(path):
				sounds[n] = load(path)
				break

	for i in range(POOL_SIZE):
		var p = AudioStreamPlayer.new()
		add_child(p)
		players.append(p)


func play(sound_name, pitch_variation = 0.08, volume_db = 0.0):
	if not sounds.has(sound_name):
		return

	var p = players[next]
	next = (next + 1) % POOL_SIZE
	p.stream = sounds[sound_name]
	p.pitch_scale = randf_range(1.0 - pitch_variation, 1.0 + pitch_variation)
	p.volume_db = volume_db
	p.play()
