extends Node3D

# A visual path for a game move. No collision shape, damage or physics on
# the residents. Receives only the position of a disc, star or a greeting.
const Book = preload("res://game/catalog.gd")
const Care = preload("res://game/care.gd")
const Props = preload("res://game/props.gd")
const Pose = Book.Moves.Pose
const Arc = Book.Moves.Arc
const MULTIPLE := {Arc.PAIR: 2, Arc.COIL: 2, Arc.ECHO: 3, Arc.FAN: 3, Arc.FOUR: 4, Arc.CROSS: 2, Arc.SIX: 6}
const EARTH := [Pose.STAMP, Pose.CLUB]
const WATER := [Pose.FIN, Pose.SHELL]
const CALLS := [Pose.CALL, Pose.CREST, Pose.BEAK]
const QUICK := [Arc.DART, Arc.CROSS, Arc.PAIR, Arc.HOOK]
const HEAVY := [Arc.FLOOR, Arc.SIX, Arc.LOB, Arc.ECHO]
var pose: int
var arc: int
var parts: Array[MeshInstance3D] = []
var starts: Array[Vector3] = []
var center := Vector3.ZERO
var scale_factor := 1.


static func sound(kind: int) -> String:
	var motion: int = Book.FRIENDS[kind].pose
	if motion in CALLS:
		return "reply%d" % kind
	if motion in EARTH:
		return "foot"
	if motion == Pose.WING or motion == Pose.FEATHER:
		return "wing"
	if motion in WATER or kind == Book.S.MOSASAURUS:
		return "fin"
	return "swoosh"


static func impact(kind: int) -> float:
	var shape: int = Book.FRIENDS[kind].arc
	return .379 if shape in QUICK else (.552 if shape in HEAVY else .464)


static func recovery(kind: int) -> float:
	return impact(kind) + .314


static func reach_bonus(kind: int) -> float:
	var shape: int = Book.FRIENDS[kind].arc
	if shape in [Arc.ECHO, Arc.DART, Arc.LOB]:
		return 2.7
	if shape in [Arc.PULSE, Arc.SKIP, Arc.COIL, Arc.PAIR]:
		return 1.58
	return 0.


func configure(id: int):
	for item in parts:
		item.free()
	parts.clear()
	starts.clear()
	pose = Book.FRIENDS[id].pose
	arc = Book.FRIENDS[id].arc
	var n: int = MULTIPLE.get(arc, 1)
	if arc == Arc.SKIP and pose in [Pose.STAMP, Pose.BEAK]:
		n = 2
	var tint := Color("ffc457").lerp(Book.HUES[id][2], .19)
	if pose in WATER or id in [Book.S.MOSASAURUS, Book.S.SPINOSAURUS]:
		tint = Color("60e0ff")
	elif pose in [Pose.CREST, Pose.NECK, Pose.FRILL]:
		tint = Color("7cebc1")
	elif pose in [Pose.FEATHER, Pose.WING]:
		tint = Color("4395ab") if pose == Pose.WING else Color("ae6936")
	for i in n:
		var shape := "wave"
		if arc == Arc.FLOOR or (pose == Pose.STAMP and arc == Arc.ECHO):
			shape = "ring"
		elif pose == Pose.FIN or (pose == Pose.BACK and arc == Arc.FAN):
			shape = "bubble"
		elif pose in [Pose.FEATHER, Pose.WING]:
			shape = "feather"
		elif (
			arc in [Arc.DART, Arc.FAN, Arc.FOUR, Arc.SIX, Arc.CROSS, Arc.HOOK]
			or (pose == Pose.HORN and arc == Arc.PAIR)
		):
			shape = "gust"
		var node := Props.make(self, shape, Vector3.ZERO, tint.lightened(.255 * (i % 2)))
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parts.append(node)
	hide()


func launch_point(a, i: int) -> Vector3:
	var sign_x := -1. if i % 2 == 0 else 1.
	match pose:
		Pose.TAIL, Pose.CLUB:
			if a.end_tail:
				var tip: AABB = a.end_tail.get_aabb()
				return a.end_tail.to_global(Vector3(.0, tip.get_center().y, tip.position.z * .863))
		Pose.FIN, Pose.WING, Pose.FEATHER, Pose.CLAW:
			if a.limbs.size():
				var joint: Node3D = a.limbs[i % a.limbs.size()]
				if pose == Pose.WING and i < a.tips.size():
					joint = a.tips[i]
				elif pose == Pose.WING and i - a.tips.size() < a.hindwings.size():
					joint = a.hindwings[i - a.tips.size()]
				return joint.to_global(joint.get_aabb().get_center())
			# Some quadrupeds have a weight-bearing thumb.
			for leg in a.legs:
				if leg.fore and leg.side == sign_x:
					return leg.paw.to_global(Vector3(-.25 * sign_x, .36, .24))
		Pose.STAMP, Pose.KICK, Pose.POUNCE:
			for leg in a.legs:
				if (leg.fore or a.biped) and leg.side == sign_x:
					return leg.paw.global_position + Vector3.UP * .127
		Pose.SHOULDER:
			return a.torso.to_global(Vector3(.61 * sign_x, .277, .73))
		Pose.SHELL, Pose.BACK:
			return a.torso.to_global(Vector3(0, .88, 0))
		Pose.FRILL, Pose.CREST, Pose.DOME:
			return a.head.to_global(Vector3(.187 * sign_x, .51, .066))
		Pose.HORN:
			return a.head.to_global(Vector3(0 if i == 2 or parts.size() == 1 else .21 * sign_x, .336, .641))
	var tip: Vector2 = Care.SNOUT[a.kind] if a.kind < Care.SNOUT.size() else a.snout
	return a.head.to_global(Vector3(0., tip.y, tip.x))


func clear():
	hide()
	starts.clear()


func sample(a, finish: Vector3, progress: float, calm: bool):
	if calm or progress <= .0 or progress >= 1.:
		clear()
		return
	if starts.is_empty():
		center = Vector3.ZERO
		for i in parts.size():
			starts.append(launch_point(a, i))
			center += starts[i]
		center /= parts.size()
	show()
	var front: Vector3 = finish - a.global_position
	front.y = 0.
	if front.length_squared() < .001:
		front = Vector3.FORWARD
	front = front.normalized()
	var right := Vector3(front.z, 0, -front.x)
	var basis_3d := Basis(right, Vector3.UP, front)
	# Thin feather vanes disappear edge-on in the side view. Keep them
	# legible as the two cameras orbit. Rings still follow the launch axis.
	var camera := get_viewport().get_camera_3d()
	if camera and (pose in [Pose.WING, Pose.FEATHER, Pose.FIN] or arc in [Arc.FAN, Arc.FOUR, Arc.SIX]):
		basis_3d = camera.global_basis.orthonormalized()
	elif camera and arc in [Arc.ECHO, Arc.PULSE, Arc.PAIR, Arc.COIL, Arc.SKIP, Arc.LOB]:
		var toward := camera.global_basis.z
		if toward.dot(front) < 0.:
			toward *= -1.
		var normal := front.lerp(toward, .31).normalized()
		var across := Vector3.UP.cross(normal).normalized()
		basis_3d = Basis(across, normal.cross(across), normal)
	for i in parts.size():
		var item := parts[i]
		var n := parts.size()
		var lane := (i - (n - 1.) * .5) * 2. / maxf(1., n - 1.)
		var t := progress
		if arc in [Arc.ECHO, Arc.SKIP] or (arc == Arc.FOUR and pose == Pose.BACK):
			var delay := i * .18
			t = clampf((progress - delay) / (1. - delay), 0., 1.)
		item.visible = t > 0.
		if not item.visible:
			continue
		var span := sin(t * PI) * scale_factor
		var pos := starts[i].lerp(finish, t)
		var radius := (.457 + t * .958) * scale_factor
		var angle := t * 1.523
		match arc:
			Arc.PAIR:
				if pose != Pose.HORN:
					pos += right * lane * span * .618
				radius *= .66
			Arc.CROSS:
				pos += (right * lane + Vector3.UP * .472) * sin(t * TAU) * scale_factor * .787
				angle = lane * 1.09
			Arc.FAN, Arc.FOUR, Arc.SIX:
				# Keep the tips countable even in profile. They leave different
				# joints, spread out at mid-flight, then meet at the same disc.
				var theta := TAU * i / n + PI * .25 if arc == Arc.FOUR else TAU * i / n
				var x := cos(theta)
				var y := sin(theta)
				if arc == Arc.FAN:
					theta = lane * 1.25
					x = (cos(theta) - .61) * signf(front.dot(basis_3d.x))
					y = sin(theta)
				pos = pos.lerp(center.lerp(finish, t), sin(t * PI) * .85)
				pos += (basis_3d.x * x + basis_3d.y * y) * span * 1.17
				angle = theta
				radius *= .72 if arc == Arc.SIX else .81
			Arc.ECHO:
				radius *= 1. - .145 * i
				if pose == Pose.STAMP:
					pos.y -= span * .41
			Arc.PULSE:
				radius *= 1.44
			Arc.FLOOR:
				pos.y = lerpf(a.global_position.y + .156, finish.y, pow(t, 4.))
				radius *= 1.42
			Arc.LOB:
				pos.y += span * 1.885
			Arc.COIL:
				pos += (right * sin(t * TAU) + Vector3.UP * cos(t * TAU)) * span * lane * .817
				radius *= .78
			Arc.HOOK:
				pos -= right * span * 1.793
				angle = PI * .5 + t * .771
			Arc.SKIP:
				if pose == Pose.STAMP:
					pos.y = lerpf(a.global_position.y + .15, finish.y, pow(t, 3.))
				pos.y += absf(sin(t * TAU)) * (.39 if pose == Pose.STAMP else .82) * scale_factor
				radius *= .88
			Arc.DART:
				angle = PI * .5
		# Let the wave converge on the disc without masking the new star.
		radius *= 1. - (.644 if arc == Arc.FLOOR else .242) * smoothstep(.707, 1., t)
		if pose in [Pose.FEATHER, Pose.WING]:
			radius *= .79
			angle = 1.096 + .461 * lane + .22 * sin(t * TAU)
		if arc == Arc.FLOOR or (pose == Pose.STAMP and arc == Arc.ECHO):
			angle = 0.
		item.global_transform = Transform3D(
			basis_3d * Basis(Vector3.BACK, angle) * Basis.from_scale(Vector3.ONE * radius), pos
		)
