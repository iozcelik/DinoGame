extends Node3D

const Clay = preload("res://game/clay.gd")
const Mandible = preload("res://game/mandible.gd")
const Rex = preload("res://game/rex.gd")
const Sculpt = preload("res://game/skin.gd")
const Wilds = preload("res://game/wilds.gd")
const Anatomy = preload("res://game/anatomy.gd")
const Visitors = preload("res://game/visitors.gd")
const Rig = preload("res://game/rig.gd")
const Book = preload("res://game/catalog.gd")
const Kind = Book.Friend
const CREAM := Color("d2c5a0")
const LEMON := Color("ffcf47")
const INK := Color("271f21")
const WHITE := Color("fffbed")
const CORAL := Color("de7857")
const HORN := Color("ad9d77")
const CLAW := Color("4a4032")

var kind: int
var style: int
var group: int
var accent: Color
var snout := Vector2(.74, -.13)
var biped := false
var mode: int
var skin: Color
var spot: Color
var ivory: Color
var torso: Node3D
var head: Node3D
var eyes: Node3D
var jaw: Node3D
var limbs: Array[Node3D] = []
var legs := []
var tips := []
var hindwings: Array[MeshInstance3D] = []
var tail: Node3D
var end_tail: Node3D
var accessory: Node3D
var base_y := 0.0
var mood := 0.0
var clock := 0.0
var stride := 0.0
var tail_phase := 0.0
var speed := 0.0
var tilt := 0.0
var bank := 0.0
var stretch := 0.0
var dancing := false
var eye_y := 0.0
var motion := 0.0
var grazing := false
var mature_head := Vector3.ONE
var mature_tail := Vector3.ONE
var activity := ""
var watch := 0.0
var attention := 0.0
var reply_time := 0.
var reply_yaw := 0.
var exertion := 0.0
var skill_time := 0.0
var ground_normal := Vector3.UP
var driven := false
var gesture := preload("res://game/gesture.gd").new()


func _init(id: int, paint := 0, hat := -1):
	kind = id
	var visitor := id in [Wilds.STEGO, Wilds.PARA, Wilds.TURTLE]
	style = Book.FRIENDS[id].style
	group = Book.Guide.PAGES[id].group
	mode = Book.FRIENDS[id].mode
	biped = style == Kind.BONCUK
	accent = Book.HUES[id][2]
	var colors := Book.palette(kind, paint)
	skin = colors[0]
	spot = colors[1]
	ivory = (CREAM if mode != Book.Habitat.SEA else Color("b6cec0")).lerp(skin, 0.41)
	if paint == 0 and Rig.cache.has(kind):
		Rig.cache[kind].build(self)
	else:
		torso = Node3D.new()
		head = Node3D.new()
		eyes = Node3D.new()
		add_child(torso)
		torso.add_child(head)
		head.add_child(eyes)
		match kind:
			_ when kind > Wilds.TURTLE:
				Anatomy.build(self)
			Wilds.TURTLE:
				Visitors.turtle(self)
			Kind.KANAT:
				_pterosaur()
			Kind.KOPUK, Kind.MAVIS:
				_swimmer()
			_:
				_walker()
		if visitor:
			Visitors.face(self)
			snout = [Vector2(.70, -.138), Vector2(.93, -.206), Vector2(.592, -.15)][id - Wilds.STEGO]
		elif id < Wilds.STEGO:
			_face()
		if paint == 0:
			Rig.new(self)
	mature_head = head.scale
	if tail:
		mature_tail = tail.scale
	wear(hat)
	clock = kind * 0.69
	_pose(0.0)


# Preserve the proportions and joint pivots of each species. Young
# animals have proportionately larger heads and shorter tails. This also
# works for a reduced-motion growth step and for borrowed herd skeletons.
func develop(size: float, youth: float):
	scale = Vector3.ONE * size
	head.scale = mature_head * (1. + .158 * youth)
	if tail:
		tail.scale = mature_tail * Vector3(1., 1., 1. - youth * .171)


func _face():
	var face := Rex.new() if kind == Kind.BONCUK else Sculpt.new()
	var lower := Mandible.new()
	var detail := Clay.new()
	var eye := Vector3(0.284, 0.081, 0.126)
	var eye_radius := 0.054
	var nose := Vector3(0.159, 0.068, 0.602)
	var profile := [
		Vector4(-0.32, 0, 0.06, 0.055),
		Vector4(-0.17, 0.038, 0.264, 0.251),
		Vector4(0.045, 0.034, 0.305, 0.306),
		Vector4(0.26, -0.017, 0.278, 0.271),
		Vector4(0.48, -0.061, 0.258, 0.205),
		Vector4(0.629, -0.074, 0.202, 0.166),
		Vector4(0.705, -0.089, 0.066, 0.091),
		Vector4(0.722, -0.1, 0.002, 0.003)
	]
	match kind:
		Kind.MINNOS:
			# The high nasal arch distinguishes this sauropod from the swimmers.
			head.scale = Vector3.ONE * .803
			profile[2] = Vector4(0.067, 0.061, 0.318, 0.338)
			eye = Vector3(0.299, 0.094, 0.119)
			nose = Vector3(0.204, 0.054, 0.529)
		Kind.BONCUK:
			face.skull(skin, ivory, spot, lower)
			eye = Rex.EYE
			eye_radius = .044
		Kind.POFUDUK:
			_frill(face)
			profile[2] = Vector4(0.038, 0.03, 0.36, 0.32)
			profile[3] = Vector4(0.26, -0.017, 0.307, 0.289)
			eye = Vector3(0.328, 0.060, 0.148)
			nose = Vector3(0.226, 0.018, 0.53)
			_beak(face, lower)
		Kind.KANAT:
			eye = Vector3(0.196, 0.049, 0.056)
			eye_radius = 0.043
			profile = [
				Vector4(-0.289, 0.018, 0.036, 0.106),
				Vector4(-0.13, 0.007, 0.197, 0.244),
				Vector4(0.055, 0.002, 0.223, 0.249),
				Vector4(0.229, -0.03, 0.198, 0.195),
				Vector4(0.381, -0.059, 0.174, 0.16),
				Vector4(0.783, -0.105, 0.10, 0.101),
				Vector4(1.129, -0.124, 0.044, 0.046),
				Vector4(1.415, -0.147, 0.002, 0.002)
			]
			face.contour(
				[
					Vector4(-1.433, 0.483, 0.005, 0.018),
					Vector4(-1.25, 0.445, 0.049, 0.069),
					Vector4(-0.81, 0.299, 0.086, 0.116),
					Vector4(-0.46, 0.206, 0.122, 0.169),
					Vector4(-0.123, 0.071, 0.179, 0.165),
					Vector4(0.047, 0.02, 0.079, 0.036)
				],
				spot,
				skin,
				Color("a54a2d"),
				16,
				3
			)
			nose = Vector3(0.142, 0.023, 0.369)
		Kind.KOPUK:
			head.scale = Vector3.ONE * 0.74
			profile[2] = Vector4(0.066, 0.021, 0.291, 0.27)
			profile[3] = Vector4(0.292, -0.016, 0.24, 0.205)
			profile[4] = Vector4(0.47, -0.044, 0.208, 0.151)
			profile[5] = Vector4(0.629, -0.072, 0.18, 0.121)
			nose = Vector3(0.15, -0.002, 0.602)
			eye = Vector3(0.256, 0.072, 0.142)
		Kind.MAVIS:
			profile = [
				Vector4(-0.38, 0.0, 0.18, 0.107),
				Vector4(-0.202, 0.006, 0.366, 0.319),
				Vector4(0.12, 0.0, 0.355, 0.282),
				Vector4(0.46, -0.014, 0.292, 0.218),
				Vector4(0.769, -0.074, 0.227, 0.163),
				Vector4(1.021, -0.106, 0.118, 0.1),
				Vector4(1.081, -0.117, 0.005, 0.02)
			]
			eye = Vector3(0.339, 0.068, 0.12)
			nose = Vector3(0.273, 0.044, 0.424)
	if kind != Kind.BONCUK:
		lower.snout(face, profile, self)
	eye_y = eye.y
	var gaze := Clay.new()
	for s in [-1.0, 1.0]:
		var e := Vector3(eye.x * s, eye.y, eye.z)
		var norm := Vector3(s * 0.883, 0.073, 0.463).normalized()
		var basis := Vector3(0, s * 1.076, 0)
		var r := eye_radius
		face.ball(e - norm * .019 + Vector3.UP * (r * .46), Vector3(1.53, .967, .74) * r, skin, basis, 16)
		gaze.ball(e - norm * r * .21, Vector3(1.4, 1.26, .648) * r, spot.darkened(.49), basis, 16)
		gaze.ball(e + norm * r * .085, Vector3(1., .89, .539) * r, Color("c28e4f"), basis, 16)
		gaze.ball(e + norm * r * .263, Vector3(.61, .64, .46) * r, Color("151310"), basis, 16)
		gaze.dot(e + norm * r * .636 + Vector3(0, r * .241, r * .107), r * .095, WHITE)
		if kind == Kind.BONCUK:
			continue
		var nostril := Vector3(nose.x * s, nose.y, nose.z)
		detail.ball(nostril, Vector3(0.019, 0.024, 0.044), spot.darkened(0.512), Vector3(0.12, -s * 0.27, s * 0.61), 12)
	face.attach_skin(head)
	lower.mount(self)
	if not detail.vertices.is_empty():
		detail.attach(head)
	gaze.attach(eyes)


func _beak(upper, lower):
	# The hooked bill curves beyond the chin. Each half moves with its own jaw.
	upper.contour(
		[
			Vector4(.535, -.031, .204, .098),
			Vector4(.647, -.028, .198, .105),
			Vector4(.715, -.050, .170, .078),
			Vector4(.81, -.117, .111, .064),
			Vector4(.853, -.184, .062, .04),
			Vector4(.869, -.25, .006, .008)
		],
		CLAW,
		HORN,
		CLAW,
		20,
		3,
		.72,
		[0., 0., 0., 0., 0., 0.]
	)
	lower.contour(
		[
			Vector4(.492, -.202, .191, .046),
			Vector4(.626, -.199, .170, .068),
			Vector4(.725, -.172, .119, .054),
			Vector4(.806, -.185, .008, .009)
		],
		CLAW,
		HORN,
		CLAW,
		18,
		3,
		.78,
		[0., 0., 0., 0.]
	)


func _frill(face):
	face.ball(Vector3(0, 0.177, -0.299), Vector3(0.867, 0.762, 0.147), spot, Vector3(-0.34, 0, 0), 28)
	face.ball(Vector3(0, 0.175, -0.24), Vector3(0.774, 0.679, 0.161), skin, Vector3(-0.34, 0, 0), 24)
	for j in range(-7, 8):
		var a := j * 0.301
		var pos := Vector3(sin(a) * 0.825, 0.181 + cos(a) * 0.687, -0.29 - cos(a) * 0.236)
		face.ball(pos, Vector3(0.099, 0.118, 0.078), HORN.lerp(skin, 0.52), Vector3(-0.34, 0, -a), 10)
		face.ball(
			pos * 0.84 + Vector3(0, 0, 0.074),
			Vector3(0.072, 0.126, 0.037),
			skin.lerp(HORN, 0.4),
			Vector3(-0.34, 0, -a),
			10
		)
	for side in [-1.0, 1.0]:
		face.tube(
			[
				Vector3(side * 0.271, 0.186, 0.082),
				Vector3(side * 0.317, 0.389, 0.305),
				Vector3(side * 0.357, 0.497, 0.59),
				Vector3(side * 0.379, 0.591, 0.855),
				Vector3(side * 0.379, 0.624, 0.937)
			],
			[0.142, 0.118, 0.072, 0.031, 0.008],
			HORN,
			14
		)
	face.tube(
		[Vector3(0, 0.012, 0.558), Vector3(0, 0.229, 0.624), Vector3(0, 0.328, 0.713)], [0.116, 0.072, 0.007], HORN, 14
	)


func _walker():
	var body := Sculpt.new()
	var outline: Array
	match kind:
		Wilds.STEGO, Wilds.PARA:
			outline = Visitors.walker(self, body)
		Kind.MINNOS:
			base_y = 1.496
			head.position = Vector3(0, 2.747, 2.116)
			outline = [
				Vector4(-1.24, -0.019, 0.29, 0.268),
				Vector4(-0.95, -0.01, 0.511, 0.477),
				Vector4(-0.58, 0.0, 0.648, 0.623),
				Vector4(0.028, 0.055, 0.734, 0.738),
				Vector4(0.483, 0.214, 0.671, 0.741),
				Vector4(0.816, 0.304, 0.576, 0.644),
				Vector4(1.011, .525, .419, .485),
				Vector4(1.21, .821, .323, .387),
				Vector4(1.377, 1.332, .267, .28),
				Vector4(1.546, 1.974, .227, .249),
				Vector4(1.814, 2.495, .195, .201),
				Vector4(2.007, 2.702, .159, .162),
				Vector4(2.184, 2.717, .137, .129)
			]
			_tail(Vector3(0, -0.032, -0.934), 3.22, 0.43)
		Kind.BONCUK:
			base_y = 1.947
			head.position = Vector3(0, .574, 1.814)
			head.scale = Vector3(.999, 1.136, 1.024)
			outline = [
				Vector4(-1.16, .044, .286, .316),
				Vector4(-.824, .059, .442, .531),
				Vector4(-.476, .066, .614, .712),
				Vector4(-.118, -.018, .66, .764),
				Vector4(.332, -.054, .613, .768),
				Vector4(.699, .018, .535, .679),
				Vector4(.957, .128, .455, .581),
				Vector4(1.154, .242, .421, .51),
				Vector4(1.347, .395, .39, .453),
				Vector4(1.568, .522, .347, .382),
				Vector4(1.81, .523, .272, .265)
			]
			_tail(Vector3(0, .051, -.806), 3.725, .479)
		Kind.POFUDUK:
			base_y = 1.105
			head.position = Vector3(0, 0.191, 1.419)
			head.scale = Vector3.ONE * 1.087
			outline = [
				Vector4(-1.286, 0.154, 0.25, 0.269),
				Vector4(-0.946, 0.136, 0.623, 0.527),
				Vector4(-0.555, 0.074, 0.73, 0.657),
				Vector4(0.053, 0.079, 0.81, 0.708),
				Vector4(0.623, 0.135, 0.687, 0.657),
				Vector4(0.988, 0.164, 0.537, 0.483),
				Vector4(1.378, 0.182, 0.352, 0.311)
			]
			_tail(Vector3(0, 0.123, -0.99), 1.78, 0.428)
	var planes: Array = []
	if kind == Kind.MINNOS:
		planes = [0., .01, .036, .071, .259, .505, .778, 1.045, 1.305, 1.245, .939, .423, .027]
	elif kind == Kind.BONCUK:
		planes = [0., 0., 0., .023, .094, .163, .268, .398, .524, .456, .16]
	body.contour(outline, skin, ivory, spot, 28, 3, 1., planes)
	body.attach_skin(torso)
	for end in [1.0, -1.0]:
		for side in [-1.0, 1.0]:
			if kind == Kind.BONCUK and end > 0:
				var arm := Sculpt.new()
				arm.tube(
					[
						Vector3.ZERO,
						Vector3(side * 0.094, -0.244, -0.022),
						Vector3(side * 0.115, -0.321, 0.142),
						Vector3(side * 0.098, -0.313, 0.26)
					],
					[0.127, 0.103, 0.067, 0.044],
					skin,
					12
				)
				for digit in [-1, 1]:
					arm.rod(
						Vector3(side * 0.1, -0.311, 0.241),
						Vector3(side * 0.1 + 0.045 * digit, -0.389, 0.351),
						0.042,
						0.014,
						CLAW
					)
				limbs.append(arm.attach_skin(torso, Vector3(side * 0.383, -0.15, .732)))
			else:
				_leg(end, side)


func _leg(end: float, side: float):
	var rex := kind == Kind.BONCUK
	var fore := end > 0
	var hip := Vector3(side * 0.47, 0.136 * end, 0.674 * end)
	var radius := 0.247 if fore else 0.296
	if kind > Wilds.TURTLE:
		var measure := Anatomy.shoulder(self, fore)
		hip = Vector3(side * measure.x, measure.y, measure.z)
		radius = measure.w
	elif rex:
		hip = Vector3(side * .439, .011, -.324)
		radius = .389
	elif kind in [Wilds.STEGO, Wilds.PARA]:
		hip = Vector3(side * .472, -.083 if fore else .181, .697 if fore else -.574)
		radius = .214 if fore else .31
	elif kind == Kind.POFUDUK:
		hip = Vector3(side * 0.526, 0.018, 0.651 * end)
		radius = 0.244 if fore else 0.291
	var ankle := .53 if rex else 0.19
	var reach := base_y + hip.y - ankle
	var upper := reach * (.618 if rex else 0.577)
	var lower := reach * (.646 if rex else 0.512)
	var a := Sculpt.new()
	if rex:
		a.contour(
			[
				Vector4(-.514, .064, .019, .02),
				Vector4(-.4, .041, .186, .24),
				Vector4(-.147, .007, .298, .446),
				Vector4(.113, -.045, .352, .548),
				Vector4(.374, -.083, .334, .489),
				Vector4(.657, -.041, .276, .383),
				Vector4(upper - .062, .016, .254, .277),
				Vector4(upper + .074, .013, .226, .222),
				Vector4(upper + .196, .028, .102, .112),
				Vector4(upper + .216, .046, .012, .024)
			],
			skin,
			skin.lerp(spot, .3),
			skin.lightened(.037),
			22,
			3,
			.63
		)
		for i in a.vertices.size():
			a.vertices[i] = a.vertices[i].rotated(Vector3.RIGHT, PI / 2.0)
			a.normals[i] = a.normals[i].rotated(Vector3.RIGHT, PI / 2.0)
			a.colors[i] = a.colors[i].lerp(spot, smoothstep(.038, .44, a.vertices[i].y) * .88)
	else:
		a.ball(Vector3(0, -upper * .293, -.03), Vector3(radius, upper * .782, radius * 1.19), skin, Vector3.ZERO, 18)
		a.tube(
			[Vector3.ZERO, Vector3(0, -upper * 0.423, 0), Vector3(0, -upper, 0)],
			[radius * 0.88, radius * 0.943, radius * 0.693],
			skin,
			14
		)
		a.dot(Vector3(0, -upper, 0), radius * 0.707, skin, 14)
	var thigh := a.attach_skin(torso, hip)
	var b := Sculpt.new()
	b.tube(
		[Vector3(0, 0.012, 0), Vector3(0, -lower * 0.348, 0), Vector3(0, -lower * 0.784, 0), Vector3(0, -lower, 0)],
		(
			[radius * .659, radius * .702, radius * .438, radius * .449]
			if rex
			else [radius * 0.674, radius * 0.724, radius * 0.514, radius * 0.573]
		),
		skin.darkened(0.045),
		14
	)
	var shin := b.attach_skin(thigh, Vector3(0, -upper, 0))
	var foot := Sculpt.new()
	if rex:
		# A high hock and long metatarsus put the weight on the three toes.
		foot.dot(Vector3.ZERO, .172, skin, 14)
		foot.tube(
			[Vector3.ZERO, Vector3(0, -.128, .043), Vector3(0, -.328, .137), Vector3(0, -.42, .185)],
			[.158, .132, .121, .149],
			skin,
			14
		)
		foot.ball(Vector3(0, -.418, .205), Vector3(.192, .108, .193), skin, Vector3.ZERO, 16)
		for j in range(-1, 2):
			var tip := Vector3(.239 * j, -.462, .661 - .114 * absf(j))
			var joint := Vector3(.129 * j, -.439, .321)
			foot.tube(
				[Vector3(.067 * j, -.41, .17), joint, tip.lerp(joint, .32), tip], [.092, .092, .072, .062], skin, 12
			)
			foot.ball(tip, Vector3(.071, .07, .094), skin, Vector3(0, j * .39, 0), 12)
			foot.tube(
				[tip, tip + Vector3(.041 * j, .021, .062), tip + Vector3(.087 * j, -.038, .167)],
				[.066, .049, .008],
				CLAW,
				10
			)
	else:
		foot.ball(Vector3(0, -.035, .065), Vector3(.196, ankle - .03, .248), skin.darkened(.069), Vector3.ZERO, 16)
		for j in range(-1, 2):
			var toe := Vector3(.116 * j, -ankle + .065, .241 - absf(j) * .036)
			foot.ball(toe, Vector3(.062, .061, .078), CLAW.lerp(HORN, .51), Vector3(0, j * .31, 0), 10)
	if fore and kind == Book.S.IGUANODON:
		foot.rod(Vector3(-side * .12, .03, .11), Vector3(-side * .25, .36, .24), .079, .005, HORN)
	var paw := foot.attach_skin(shin, Vector3(0, -lower, 0))
	legs.append(
		{
			"thigh": thigh,
			"shin": shin,
			"paw": paw,
			"fore": fore,
			"side": side,
			"upper": upper,
			"lower": lower,
			"reach": reach,
			"bend": -1.0 if fore else 1.0
		}
	)


func _tail(root: Vector3, length: float, r: float):
	var marine := mode == Book.Habitat.SEA
	var fall := -0.136 if marine else (-0.203 if biped else -0.423)
	var base := Sculpt.new()
	base.contour(
		[
			Vector4(-length * 0.54, fall, r * 0.389, r * 0.467),
			Vector4(-length * 0.38, fall * 0.75, r * 0.546, r * 0.635),
			Vector4(-length * 0.181, fall * 0.272, r * 0.757, r * 0.81),
			Vector4(0, 0, r, r),
			Vector4(0.29, 0, r * 1.102, r * 1.071)
		],
		skin,
		ivory,
		spot,
		18
	)
	if kind == Wilds.STEGO:
		Visitors.tail_plates(base)
	if kind > Wilds.TURTLE:
		Anatomy.Plates.tail_base(self, base, length, r, fall)
	tail = base.attach_skin(torso, root)
	var tip := Sculpt.new()
	var fluke := kind == Kind.MAVIS
	var end_y := 0.15 if marine else 0.075
	tip.contour(
		[
			Vector4(-length * 0.49, end_y, 0.006, 0.009),
			Vector4(-length * 0.41, end_y * 0.76, 0.049, 0.161 if fluke else 0.047),
			Vector4(-length * 0.25, 0.016, r * 0.182, r * 0.31 if fluke else r * 0.216),
			Vector4(-length * 0.119, -0.026, r * 0.289, r * 0.347),
			Vector4(0, 0, r * 0.393, r * 0.46),
			Vector4(0.137, 0.021, r * 0.427, r * 0.477)
		],
		skin,
		ivory,
		spot,
		15
	)
	if fluke:
		tip.tube(
			[
				Vector3(0, -0.638, -1.329),
				Vector3(0, -0.321, -1.061),
				Vector3(0, 0.08, -0.895),
				Vector3(0, 0.391, -1.108),
				Vector3(0, 0.673, -1.363)
			],
			[0.003, 0.059, 0.092, 0.059, 0.004],
			spot,
			14,
			2.37
		)
	if kind == Wilds.STEGO:
		Visitors.tail_tip(tip)
	if kind > Wilds.TURTLE:
		Anatomy.Plates.tail_tip(self, tip, length)
	end_tail = tip.attach_skin(tail, Vector3(0, fall, -length * 0.524))


func _pterosaur():
	base_y = 1.358
	head.position = Vector3(0, 0.369, 1.042)
	var body := Sculpt.new()
	body.contour(
		[
			Vector4(-1.026, -0.02, 0.014, 0.019),
			Vector4(-0.646, -0.027, 0.188, 0.171),
			Vector4(-0.261, -0.021, 0.322, 0.315),
			Vector4(0.163, 0.017, 0.354, 0.392),
			Vector4(0.453, 0.085, 0.267, 0.252),
			Vector4(0.701, 0.242, 0.152, 0.181),
			Vector4(0.985, 0.339, 0.149, 0.118),
			Vector4(1.115, 0.33, 0.076, 0.065)
		],
		skin,
		ivory,
		spot,
		21
	)
	for s in [-1.0, 1.0]:
		body.tube(
			[Vector3(0.201 * s, -0.03, -0.304), Vector3(0.367 * s, -0.207, -0.558), Vector3(0.329 * s, -0.142, -0.956)],
			[0.117, 0.079, 0.049],
			skin,
			10
		)
		for toe in 3:
			body.rod(
				Vector3(0.329 * s, -0.142, -0.956),
				Vector3(s * 0.341 + (toe - 1) * 0.076, -0.19, -1.141),
				0.032,
				0.009,
				CLAW
			)
		var arm := Sculpt.new()
		var hand := Sculpt.new()
		var shoulder := Vector3(0.201 * s, 0.096, 0.118)
		var wrist := Vector3(1.256 * s, 0.063, 0.326)
		var leading := [
			Vector3(0, 0, 0.252),
			Vector3(s * 0.389, 0.088, 0.113),
			Vector3(s * 0.76, 0.071, 0.197),
			wrist,
			Vector3(s * 1.845, 0.033, 0.259),
			Vector3(s * 2.417, 0.006, 0.059),
			Vector3(s * 2.914, -0.054, -0.136),
			Vector3(s * 3.363, -0.12, -0.364)
		]
		var trailing := [
			Vector3(0, -0.142, -0.759),
			Vector3(s * 0.389, -0.181, -0.802),
			Vector3(s * 0.76, -0.163, -0.59),
			Vector3(s * 1.256, -0.085, -0.447),
			Vector3(s * 1.845, -0.076, -0.364),
			Vector3(s * 2.417, -0.056, -0.286),
			Vector3(s * 2.914, -0.101, -0.233),
			leading[-1]
		]
		for i in 7:
			var section := arm if i < 3 else hand
			var offset := Vector3.ZERO if i < 3 else wrist
			var color := skin.lerp(Color("bd9379"), 0.35 if i < 5 else 0.17)
			for k in 4:
				var a := k / 4.0
				var b := (k + 1) / 4.0
				var p0: Vector3 = leading[i].lerp(trailing[i], a) - offset + Vector3.UP * sin(a * PI) * 0.086
				var p1: Vector3 = leading[i].lerp(trailing[i], b) - offset + Vector3.UP * sin(b * PI) * 0.086
				var p2: Vector3 = leading[i + 1].lerp(trailing[i + 1], a) - offset + Vector3.UP * sin(a * PI) * 0.086
				var p3: Vector3 = leading[i + 1].lerp(trailing[i + 1], b) - offset + Vector3.UP * sin(b * PI) * 0.086
				var tone := color.lerp(spot, 0.094 if k < 3 else 0.47)
				section.triangle(p0, p1, p2, tone)
				section.triangle(p2, p1, p3, tone)
			section.rod(leading[i] - offset, leading[i + 1] - offset, 0.107 - i * 0.014, 0.093 - i * 0.014, spot, 10)
			section.rod(trailing[i] - offset, trailing[i + 1] - offset, 0.027, 0.023, spot, 8)
			section.rod(leading[i] - offset, trailing[i] - offset, 0.027, 0.009, skin, 7)
		for finger in 3:
			arm.rod(wrist, wrist + Vector3((finger - 1) * 0.087, 0.055, 0.17), 0.041, 0.016, HORN)
		var limb := arm.attach_skin(torso, shoulder)
		limbs.append(limb)
		tips.append(hand.attach_skin(limb, wrist))
	body.attach_skin(torso)


func _swimmer():
	base_y = 0.937
	var long_neck := kind == Kind.KOPUK
	var body := Sculpt.new()
	if long_neck:
		head.position = Vector3(0, 0.686, 2.31)
		body.contour(
			[
				Vector4(-1.237, -0.018, 0.125, 0.104),
				Vector4(-0.957, 0.004, 0.416, 0.267),
				Vector4(-0.435, 0.017, 0.656, 0.436),
				Vector4(0.08, 0.014, 0.692, 0.496),
				Vector4(0.581, 0.022, 0.539, 0.393),
				Vector4(0.911, 0.027, 0.325, 0.265),
				Vector4(1.309, 0.116, 0.211, 0.208),
				Vector4(1.688, 0.326, 0.181, 0.197),
				Vector4(2.045, 0.579, 0.156, 0.157),
				Vector4(2.298, 0.655, 0.136, 0.133),
				Vector4(2.442, 0.634, 0.084, 0.081)
			],
			skin,
			ivory,
			spot,
			24
		)
		_tail(Vector3(0, 0, -1.064), 1.31, 0.226)
	else:
		head.position = Vector3(0, 0.093, 1.318)
		body.contour(
			[
				Vector4(-1.354, -0.029, 0.184, 0.196),
				Vector4(-0.942, 0, 0.377, 0.432),
				Vector4(-0.4, 0.022, 0.496, 0.549),
				Vector4(0.184, 0, 0.561, 0.542),
				Vector4(0.783, 0.035, 0.464, 0.419),
				Vector4(1.113, 0.084, 0.341, 0.301),
				Vector4(1.448, 0.077, 0.242, 0.231)
			],
			skin,
			ivory,
			spot,
			24
		)
		_tail(Vector3(0, 0.018, -0.884), 2.7, 0.404)
	body.attach_skin(torso)
	for fore in [1.0, -1.0]:
		for s in [-1.0, 1.0]:
			var fin := Sculpt.new()
			fin.tube(
				[
					Vector3.ZERO,
					Vector3(s * 0.215, -0.074, 0.001),
					Vector3(s * 0.495, -0.113, -0.085),
					Vector3(s * 0.741, -0.147, -0.26),
					Vector3(s * 1.026, -0.183, -0.473),
					Vector3(s * 1.271, -0.175, -0.698),
					Vector3(s * 1.383, -0.127, -0.834)
				],
				[0.183, 0.272, 0.296, 0.237, 0.153, 0.088, 0.002],
				skin,
				16,
				0.303,
				spot
			)
			var limb := fin.attach_skin(torso, Vector3(0.409 * s, -0.127, fore * 0.523))
			if fore < 0:
				limb.scale *= 0.827 if long_neck else 0.684
			if not long_neck:
				limb.scale *= 0.874
			limbs.append(limb)


func wear(id: int):
	if accessory:
		accessory.queue_free()
		accessory = null
	if id < 0:
		return
	var gift := Clay.new()
	match id:
		0:
			for i in 6:
				var a := TAU * i / 6
				gift.ball(
					Vector3(-0.359 + cos(a) * 0.141, 0.354 + sin(a) * 0.141, 0.269),
					Vector3(0.092, 0.105, 0.059),
					Color("ff5e95")
				)
			gift.dot(Vector3(-0.359, 0.354, 0.321), 0.102, LEMON)
		1:
			for s in [-1, 1]:
				gift.ball(Vector3(s * 0.235, 0.402, 0.249), Vector3(0.208, 0.137, 0.109), LEMON)
				gift.ball(Vector3(s * 0.235, 0.423, 0.282), Vector3(0.171, 0.101, 0.101), Color("2f7fd5"))
			gift.rod(Vector3(-0.34, 0.42, 0.253), Vector3(0.34, 0.42, 0.253), 0.042, 0.042, LEMON)
		2:
			gift.ball(Vector3(0, 0.519, 0), Vector3(0.432, 0.215, 0.426), WHITE)
			gift.ball(Vector3(0, 0.427, 0), Vector3(0.411, 0.096, 0.443), Color("3051a5"))
			gift.dot(Vector3(0, 0.736, 0), 0.084, CORAL)
		3:
			_star(gift, Vector3(0.331, 0.313, 0.336), 0.271)
		4:
			gift.tube([Vector3(0, 0.331, 0), Vector3(0, 0.55, 0)], [0.392, 0.45], LEMON, 20)
			for i in 7:
				var a := TAU * i / 7
				var peak := Vector3(sin(a) * 0.474, 0.79, cos(a) * 0.474)
				gift.rod(Vector3(sin(a) * 0.351, 0.512, cos(a) * 0.351), peak, 0.179, 0.022, LEMON)
				gift.dot(peak, 0.064, CORAL)
	accessory = gift.attach(head)
	accessory.scale *= [0.67, 0.565, 0.61, 0.88, 0.81, 0.677][style]
	accessory.position.y = [0.051, 0.026, 0.013, 0.04, 0.056, 0.016][style]
	if kind > Wilds.TURTLE:
		accessory.position += Anatomy.crown_offset(self, id)
	if id == 1:
		accessory.position.z = 0.026


static func _star(part, center: Vector3, r: float):
	for i in 5:
		var a := i * TAU / 5
		var tip := center + Vector3(sin(a), cos(a), 0) * r
		part.rod(center, tip, r * 0.49, 0.006, LEMON)
		part.dot(tip, 0.031, LEMON)


func celebrate():
	mood = 1.0


func call_towards(target: Vector3):
	var d := target - global_position
	reply_yaw = clampf(angle_difference(rotation.y, atan2(d.x, d.z)), -.84, .84)
	reply_time = 1.14


func step_length() -> float:
	# The stride lengthens as the animal picks up speed. A sprint should
	# extend the stride rather than cycle the legs several times faster.
	var pace := smoothstep(.13, 1.32, speed)
	match style:
		Kind.BONCUK:
			return lerpf(1.19, 2.982, pace)
		Kind.POFUDUK:
			return lerpf(.641, 1.63, pace)
	return lerpf(.92, 1.938, pace)


func tread(distance: float, normal: Vector3):
	# Terrain normals are in world space. The feet are solved in body space.
	driven = true
	ground_normal = normal.rotated(Vector3.UP, -rotation.y)
	var advance := PI * distance / step_length()
	stride = fposmod(stride + advance, TAU)
	tail_phase = fposmod(tail_phase + advance * .21, TAU)


func _process(dt: float):
	clock += dt
	mood = maxf(0.0, mood - dt)
	motion = lerpf(motion, speed, 1.0 - exp(-dt * 11.0))
	if not driven:
		var advance := dt * motion * (9.22 if biped else 10.91)
		stride = fposmod(stride + advance, TAU * 100.)
		tail_phase = fposmod(tail_phase + advance * (.44 if mode == Book.Habitat.SEA else .21), TAU)
	_pose(dt)


func _pose(dt: float):
	exertion = move_toward(exertion, 1.0 if skill_time > 0 else 0.0, 3.7 * dt)
	var joy := mood if not dancing else 1.0
	var t := clock
	var breath := sin(t * 2.03) * 0.021
	var bounce := (-cos(stride * 2.0) * 0.057 if biped else sin(stride * 2.0) * 0.026) * motion
	torso.position.y = base_y + breath + bounce + absf(sin(t * 7.0)) * joy * 0.113
	torso.rotation = Vector3(tilt - stretch * 0.166, sin(stride) * motion * 0.032, sin(t * 5.1) * joy * 0.111)
	var browse := smoothstep(0.21, 0.93, sin(t * 0.914)) if grazing else 0.0
	browse *= (1.0 - attention) * (1.0 - smoothstep(.1, .5, motion))
	torso.rotation.x += browse * 0.261
	head.rotation = Vector3(
		.044 + sin(t * 2.33) * 0.034 - joy * 0.108 + browse * 0.47,
		sin(t * 1.24) * 0.134 + bank * 0.21 + watch * attention,
		sin(t * 1.49) * 0.041
	)
	if exertion > 0.:
		gesture.talent(self, exertion)
	eyes.scale.y = clampf(absf(fmod(t, 4.04) - 1.81) * 12.1, 0.07, 1.0)
	eyes.position.y = (1.0 - eyes.scale.y) * eye_y
	if tail:
		var swimming := mode == Book.Habitat.SEA
		var wave := t * 2.28 + tail_phase
		var amplitude := .084 + motion * (.336 if swimming else .094)
		if kind == Kind.MAVIS:
			amplitude += exertion * .256
			wave += sin(t * 4.33) * .67 * exertion
		tail.rotation.y = sin(wave) * amplitude + bank * 0.37
		tail.rotation.x = cos(t * 2.15) * 0.044 - joy * 0.091
		end_tail.rotation.y = sin(wave - 1.12) * amplitude * 1.06
		end_tail.rotation.x = cos(t * 2.155 - 1.04) * 0.064
	gesture.pose(self, browse)
	if reply_time > 0.:
		reply_time = maxf(0., reply_time - dt)
		var weight := smoothstep(0., .38, reply_time) * (1. - smoothstep(.85, 1.14, reply_time))
		head.rotation.y = lerp_angle(head.rotation.y, reply_yaw, weight)
		head.rotation.x -= weight * (.228 + browse * .34)
		jaw.rotation.x += weight * (.229 + .074 * sin(clock * 18.))
	match mode:
		Book.Habitat.LAND:
			for leg in legs:
				_plant(leg, torso.position.y - base_y)
			for i in limbs.size():
				limbs[i].rotation = Vector3(sin(stride + PI * i) * motion * 0.25, .0, .0)
				gesture.arm(self, i)
		Book.Habitat.AIR:
			torso.rotation.z += bank
			# Short bursts of wingbeats alternate with gliding.
			var flap := 0.11 + 0.89 * smoothstep(-0.35, 0.18, sin(t * 1.17))
			flap = clampf(flap + maxf(0.0, -tilt), 0.16, 1.0) * (1.0 - .92 * exertion)
			torso.position.y += sin(t * 5.17 - 0.48) * 0.137 * flap
			for i in limbs.size():
				var s := -1.0 if i == 0 else 1.0
				limbs[i].rotation.z = s * (sin(t * 5.17) * 0.308 * flap + 0.071)
				tips[i].rotation.z = s * (sin(t * 5.17 - 1.18) * 0.229 * flap - 0.087)
				tips[i].rotation.x = sin(t * 5.17 - 0.74) * 0.113 * flap
				gesture.wings(self, i, s)
		Book.Habitat.SEA:
			torso.rotation.z += bank * 0.47 + sin(t * 2.8) * 0.047
			torso.position.y += sin(t * 2.28) * 0.111
			for i in limbs.size():
				var s := 1.0 if i % 2 else -1.0
				var swim := t * 3.17 + stride * 0.24 - (i / 2) * 1.83
				if kind in [Kind.KOPUK, Wilds.TURTLE]:
					swim += .71 * cos(4.1 * t) * exertion
				limbs[i].rotation.z = s * sin(swim) * 0.381
				limbs[i].rotation.x = cos(swim) * 0.179
				limbs[i].rotation.y = s * cos(swim) * 0.376
				gesture.fins(self, i, s)


# Two-link IK. During stance the foot travels back relative to the trunk.
# During the return stroke it lifts clear before the next plant.
func _plant(leg: Dictionary, bounce: float):
	var phase := stride + (PI if leg.side < 0.0 else 0.0)
	if leg.fore:
		phase += 1.96
	var swing := clampf(motion, 0.0, 1.0)
	var reach := float(leg.reach)
	# The planted toe travels at ground speed in torso space. Shorten the
	# stance interval at a run so that the ankle stays within IK reach.
	var span := step_length()
	var contact := minf(span * 1.11, reach * (1.254 if biped else .843))
	var stance := contact / span
	var portion := fposmod(phase / PI - .50, 2.0)
	var progress := clampf((portion - stance) / (2. - stance), 0., 1.)
	var length_fwd := contact * .5 * smoothstep(0., .33, swing)
	var arc := 1. - 2. * portion / stance if portion < stance else 2. * smoothstep(0., 1., progress) - 1.
	var step_y := sin(progress * PI) * swing * (.327 if biped else .191) * (.79 + .21 * swing)
	var hip: Vector3 = leg.thigh.position
	var target := hip + Vector3(0, -reach + step_y + stretch * 0.088, arc * length_fwd)
	target += gesture.step(self, leg)
	if biped:
		target.y += stretch * .139
		target.z -= stretch * .106
	elif leg.fore:
		target.y += stretch * .137
		target.z += stretch * .091
	var n := ground_normal
	target.y -= (n.x * target.x + n.z * target.z) / maxf(n.y, 0.5) + bounce
	var delta := torso.basis.transposed() * target - hip
	var z := delta.z
	var y := -delta.y
	var a := float(leg.upper)
	var b := float(leg.lower)
	var d := clampf(sqrt(y * y + z * z), absf(a - b) + 0.001, a + b - 0.001)
	var thigh_angle := -atan2(z, y) - float(leg.bend) * acos(clampf((d * d + a * a - b * b) / (2.0 * d * a), -1.0, 1.0))
	var shin_angle := float(leg.bend) * acos(clampf((d * d - a * a - b * b) / (2.0 * a * b), -1.0, 1.0))
	leg.thigh.rotation.x = thigh_angle
	leg.shin.rotation.x = shin_angle
	leg.paw.rotation.x = (-thigh_angle - shin_angle + step_y * 0.61 - torso.rotation.x + atan2(n.z, n.y))
	leg.paw.rotation.z = -atan2(n.x, n.y)
