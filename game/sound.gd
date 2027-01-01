extends Node

const Book = preload("res://game/catalog.gd")

var profile
var voice := AudioStreamPlayer.new()
var chime := AudioStreamWAV.new()
var channels: Array[AudioStreamPlayer] = []
var index := 0
var stage := -1
var quiet := false
var pulse := 0.0
var tick := 0
var pending := ""
var follow_up := ""
var delay := 0.0
var played := ""
var breathe := .0
var previous_tip := ""
var tip_cooldown := .0
var effects: Array[AudioStreamPlayer] = []
var action_foley := AudioStreamPlayer.new()
var actions := {}
var breath := AudioStreamPlayer.new()
var ambience := AudioStreamPlayer.new()
var habitat := -1
var landscape := ""
const SCALE := [0, 2, 4, 7, 9, 12, 14, 16, 19]
const BASS := [0, -5, -3, -8]


func _ready():
	add_child(voice)
	voice.finished.connect(_next_voice)
	add_child(ambience)
	add_child(action_foley)
	breath.stream = preload("res://art/field/sniff.ogg")
	breath.volume_db = -13.
	add_child(breath)
	var names := ["munch", "sip", "swoosh", "call", "crunch", "camera", "sweep"]
	for kind in Book.COUNT:
		names.append("reply%d" % kind)
	for key in names:
		var player := AudioStreamPlayer.new()
		player.stream = load("res://art/field/%s.ogg" % key)
		add_child(player)
		actions[key] = player
	for kind in ["foot", "wing", "fin"]:
		var effect := AudioStreamPlayer.new()
		effect.stream = load("res://art/field/%s.ogg" % kind)
		effects.append(effect)
		add_child(effect)
	for i in 10:
		var channel := AudioStreamPlayer.new()
		add_child(channel)
		channels.append(channel)
	chime.mix_rate = 22050
	chime.format = AudioStreamWAV.FORMAT_16_BITS
	var frames := PackedByteArray()
	frames.resize(chime.mix_rate * 2)
	for i in chime.mix_rate:
		var t := float(i) / chime.mix_rate
		var p := t * TAU * 523.25
		var note := sin(p) * 0.7 + sin(p * 2.011) * exp(-8 * t) * 0.168 + sin(p * 4.0) * 0.086 * exp(-19 * t)
		frames.encode_s16(i * 2, int(30000 * note * exp(-5.9 * t) * minf(1, t * 135)))
	chime.data = frames


func stop_voice():
	voice.stop()
	pending = ""
	follow_up = ""


func say(id: String, wait := 0.0, then := ""):
	stop_voice()
	played = id
	if profile.sound and profile.narration and not id.is_empty():
		pending = id
		delay = wait
		follow_up = then


# A tap on Dinle requests a single clip even with automatic narration off.
func read_aloud(id: String):
	stop_voice()
	if profile.sound:
		played = id
		pending = id
		delay = 0.


# The child can always interrupt a tip with a deliberate action. Automatic
# reminders wait for a natural gap, and never queue stale directions.
func suggest(id: String, wait := .0) -> bool:
	if not profile.sound or not profile.narration:
		return true
	if voice.playing or pending or follow_up or breathe > 0.:
		return false
	if id == previous_tip and tip_cooldown > 0.:
		return false
	previous_tip = id
	tip_cooldown = 9.
	say(id, wait)
	return true


func _next_voice():
	breathe = .32
	if not follow_up.is_empty():
		say(follow_up, .32)


func note(step: int, db := -6.0):
	if profile.sound:
		_play(SCALE[posmod(step, SCALE.size())], db)


func _play(semitones: int, db: float):
	var player := channels[index]
	index = (index + 1) % channels.size()
	player.stream = chime
	player.pitch_scale = pow(2.0, float(semitones) / 12.0)
	player.volume_db = db
	player.play()


func _process(dt):
	breathe = maxf(.0, breathe - dt)
	tip_cooldown = maxf(.0, tip_cooldown - dt)
	if not profile.sound:
		stop_voice()
		ambience.stop()
		breath.stop()
		action_foley.stop()
		for player in actions.values():
			if player.playing:
				player.stop()
		for effect in effects:
			if effect.playing:
				effect.stop()
		for player in channels:
			if player.playing:
				player.stop()
		return
	if not pending.is_empty():
		delay -= dt
		if delay <= 0:
			voice.stream = load("res://art/voice/" + pending + ".ogg")
			voice.play()
			pending = ""
	_environment()
	if quiet:
		return

	pulse -= dt
	if pulse <= 0:
		pulse = 0.41 if stage != 4 else 0.32
		var level := -31.0 if voice.playing else (-28.0 if stage >= 0 and stage != 4 else -20.0)
		var bar := tick / 8
		var root: int = BASS[bar % 4]
		if tick % 8 == 0:
			_play(root - 19, level)
		if tick % 4 == 2:
			_play(root - 5 if tick % 8 == 2 else root, level - 4)
		if tick % 16 in [1, 4, 9, 11, 12]:
			var degrees := [0, 2, 3, 4, 5, 7]
			var degree: int = degrees[posmod(tick * 3 + bar + stage, degrees.size())]
			_play(SCALE[degree] - 12, level - 3)
		tick = (tick + 1) % 128


func sniff():
	if profile.sound:
		breath.play()


func effect(key: String, kind := 0):
	if not profile.sound or quiet or not actions.has(key):
		return
	var player: AudioStreamPlayer = actions[key]
	player.volume_db = -19. if voice.playing else -12.
	player.pitch_scale = .94 + .052 * (kind % 5)
	player.play()


func strike(kind: int):
	if not profile.sound or quiet:
		return
	var sample := preload("res://game/strike_trail.gd").sound(kind)
	var element := ["foot", "wing", "fin"].find(sample)
	action_foley.stream = effects[element].stream if element >= 0 else actions[sample].stream
	action_foley.volume_db = -16. if voice.playing else -9.
	action_foley.pitch_scale = .97 if element < 0 else clampf(1.175 - Book.MEASURES[kind] * .017, .78, 1.14)
	action_foley.play()


func movement(habitat: int, step_id: int):
	if not profile.sound or quiet or stage < 0 or effects.is_empty():
		return
	var player := effects[habitat]
	player.pitch_scale = 0.94 + 0.035 * (step_id % 5)
	player.volume_db = -22.0 if voice.playing else -15.0
	player.play()


func _environment():
	if stage < 0 or habitat < 0:
		if ambience.playing:
			ambience.stop()
		return
	var scene: String = ["coast" if stage == 2 else "forest", "high", "deep"][habitat]
	if scene != landscape:
		landscape = scene
		var ambiance_clip := load("res://art/field/%s.ogg" % scene) as AudioStreamOggVorbis
		ambiance_clip.loop = true
		ambience.stream = ambiance_clip
	ambience.volume_db = -31.0 if quiet or voice.playing else -21.5
	if not ambience.playing:
		ambience.play()
