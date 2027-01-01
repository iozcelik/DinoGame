extends Node3D

# Light, short-lived marks around the active player. Shared by the
# expedition and book. Never attach these to cached wildlife skeletons.
const Book = preload("res://game/catalog.gd")
const Props = preload("res://game/props.gd")
var icon: String
var count := 4
var mark_scale := 1.


func _init(kind: int):
	var card: Dictionary = Book.FRIENDS[kind]
	icon = card.icon
	var key := "light"
	var tint := Color("ffd67b")
	match icon:
		"meal", "neck", "frond":
			key = "leaf_marker"
			tint = Color("bcdf7d")
			mark_scale = .385
		"drop", "dive", "scallop":
			key = "bubble"
			tint = Color("7edcf3")
			mark_scale = .578
		"glide", "jump":
			key = "feather"
			tint = Color("f2e1a3")
			mark_scale = .49
		"moon", "sun", "egg":
			key = "star"
			mark_scale = .235
		"scent", "track":
			key = "print"
			mark_scale = .897
		"push", "land", "shield", "target", "call", "family", "compass", "eye":
			key = "ring"
			tint = Color("91e3cc")
			count = 2
	for i in count:
		var item := Props.make(self, key, Vector3.ZERO, tint)
		item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hide()


func sample(actor, elapsed: float, strength: float, calm: bool):
	visible = strength > .001 and not calm
	if not visible:
		return
	for i in count:
		var item := get_child(i) as MeshInstance3D
		var t := fposmod(elapsed * .78 + float(i) / count, 1.)
		var sign_x := 1. if i % 2 else -1.
		var angle := t * TAU
		var r := mark_scale * minf(strength, sin(PI * t))
		match icon:
			"push", "land", "shield", "target", "call", "family", "compass", "eye":
				item.position = Vector3(0, .155 + .13 * t, 0)
				r *= 1.25 + 1.92 * t
			"track", "scent":
				item.position = Vector3(sign_x * .274, .174, .76 + t * 3.29)
			"neck", "frond", "meal":
				item.position = actor.head.position + actor.torso.position + Vector3(.537 * sign_x, .72 - 1.1 * t, .816)
				item.rotation = Vector3(.0, angle * .54, sign_x * t)
			"fluke", "rush", "jump", "glide":
				item.position = Vector3(.983 * sign_x, actor.base_y * .47 + .38 * sin(angle), 1.14 - 3.58 * t)
				item.rotation.z = sign_x * angle
			_:
				item.position = Vector3(1.06 * cos(angle), actor.base_y + t * 1.35, 1.17 * sin(angle))
				item.rotation.y = angle
		item.scale = Vector3.ONE * maxf(.01, r)
