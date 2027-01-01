extends SceneTree

# Decode the imported assets through Godot's actual playback path. When an
# APK is supplied, the imported stream must be the same one in the package.
const Book = preload("res://game/catalog.gd")
var packaged: ZIPReader
var seconds := .0
var quietest := INF
var loudest := -INF


func _measure(path: String) -> bool:
	if packaged:
		var remap := ConfigFile.new()
		if remap.load(path + ".import") != OK:
			return false
		var imported: String = remap.get_value("remap", "path")
		var embedded := packaged.read_file("assets/" + imported.trim_prefix("res://"))
		if embedded.is_empty() or embedded != FileAccess.get_file_as_bytes(imported):
			printerr("Packaged stream differs from local import")
			return false
	var clip := load(path) as AudioStreamOggVorbis
	if not clip or clip.loop or clip.get_length() < .20:
		return false
	var rate := AudioServer.get_mix_rate()
	var frames := ceili(rate * clip.get_length())
	var player := clip.instantiate_playback()
	player.start()
	var samples := player.mix_audio(1., frames)
	player.stop()
	if absi(samples.size() - frames) > rate * .06:
		printerr("Expected %d frames, decoded %d" % [frames, samples.size()])
		return false
	# Mono recordings are identical in both channels after mixing.
	var energy := .0
	var peak := .0
	var first := -1
	var last := -1
	for i in samples.size():
		var value := absf(samples[i].x)
		energy += value * value
		peak = maxf(peak, value)
		if value > .008:
			if first < 0:
				first = i
			last = i
	var db := linear_to_db(sqrt(energy / samples.size()))
	var onset := float(first) / rate
	var tail := float(samples.size() - last) / rate
	if not is_finite(db) or db < -25. or db > -15. or peak >= 1. or first < 0 or onset > .35 or tail > .42:
		printerr("Level %.2f dBFS, peak %.3f, leading %.3f s, trailing %.3f s" % [db, peak, onset, tail])
		return false
	quietest = minf(quietest, db)
	loudest = maxf(loudest, db)
	seconds += clip.get_length()
	return true


func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		packaged = ZIPReader.new()
		if args.size() > 1 or packaged.open(args[0]) != OK:
			printerr("FAILED expected one readable APK")
			quit(1)
			return
	var count := 0
	for file in DirAccess.get_files_at("res://art/voice"):
		if not file.ends_with(".ogg"):
			continue
		if not _measure("res://art/voice/" + file):
			printerr("FAILED speech ", file)
			quit(1)
			return
		count += 1
	if packaged:
		packaged.close()
	var lines: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tools/narration.tr.json"))
	if count != lines.size() + 4 * Book.COUNT or loudest - quietest > 5.:
		printerr("FAILED speech %d clips, levels %.2f to %.2f dBFS" % [count, quietest, loudest])
		quit(1)
		return
	print("PASS speech %d clips, %.1f s, RMS %.2f to %.2f dBFS, APK %s" % [
		count, seconds, quietest, loudest, packaged != null
	])
	quit()
