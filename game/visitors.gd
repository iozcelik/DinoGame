extends RefCounted

# Non-playable animals. The walkers use the same ground contact solver as the
# playable quadrupeds. The shell, dorsal plates and crest move with their bones.
const Sculpt = preload("res://game/skin.gd")
const Clay = preload("res://game/clay.gd")
const Wilds = preload("res://game/wilds.gd")
const PALETTES := [
	[Color("7e7855"), Color("484833")], [Color("ae7952"), Color("4d3833")], [Color("73948a"), Color("243f40")]
]


static func walker(animal, body) -> Array:
	if animal.kind == Wilds.STEGO:
		animal.base_y = 1.248
		animal.head.position = Vector3(0, -.281, 1.928)
		animal.head.scale *= .812
		# Offsetting the two rows lets the tall, flattened plates interleave.
		var heights := [.871, 1.083, 1.172, 1.057, .874, .709, .476, .324, .207, .13]
		var roots := [.63, .834, .944, .948, .831, .703, .528, .347, .174, -.01]
		for i in heights.size():
			_plate(body, -1.292 + i * .332, roots[i], heights[i], -1 if i % 2 else 1)
		animal._tail(Vector3(0, .239, -1.077), 3.315, .456)
		return [
			Vector4(-1.363, .208, .296, .331),
			Vector4(-1.06, .254, .517, .659),
			Vector4(-.693, .216, .668, .793),
			Vector4(-.215, .119, .783, .822),
			Vector4(.298, .037, .752, .71),
			Vector4(.764, -.03, .536, .567),
			Vector4(1.126, -.118, .393, .426),
			Vector4(1.489, -.203, .27, .258),
			Vector4(1.844, -.285, .178, .177),
			Vector4(2.02, -.292, .148, .135)
		]
	animal.base_y = 1.479
	animal.head.position = Vector3(0, .885, 1.874)
	animal._tail(Vector3(0, .153, -1.016), 3.981, .428)
	return [
		Vector4(-1.32, .126, .304, .303),
		Vector4(-.972, .179, .476, .544),
		Vector4(-.575, .181, .59, .726),
		Vector4(-.067, .112, .707, .742),
		Vector4(.354, .089, .644, .694),
		Vector4(.742, .141, .502, .567),
		Vector4(1.058, .294, .367, .425),
		Vector4(1.239, .497, .303, .333),
		Vector4(1.424, .747, .251, .294),
		Vector4(1.701, .866, .24, .25),
		Vector4(1.916, .865, .212, .197)
	]


static func _plate(mesh, z: float, base: float, h: float, side: int):
	# An asymmetric, leaf-shaped cross section, narrowing to a blunt tip.
	var widths := [.21, .271, .29, .172, .035, .004]
	var levels := [0., .21, .51, .803, .987, 1.]
	var start: int = mesh.vertices.size()
	const N := 12
	for i in levels.size():
		var t: float = levels[i]
		var col := Color("4f4734").lerp(Color("a34c2b"), smoothstep(.02, .48, t))
		col = col.lerp(Color("cf9053"), smoothstep(.42, 1., t))
		for j in N:
			var theta := TAU * j / N
			var x := (.103 * side + .106 * side * t + .094 * cos(theta) * (1. - .84 * t)) * h
			var dz: float = widths[i] * h * sin(theta) - t * t * .122 * h
			mesh.vertices.append(Vector3(x, base + t * h - .045, z + dz))
			mesh.normals.append(Vector3(cos(theta), (t - .31) * .672, .416 * sin(theta)).normalized())
			mesh.colors.append(col.darkened(.101 if j % 2 else 0.))
			if i > 0:
				var a := start + i * N + j
				var b := start + i * N + (j + 1) % N
				mesh.indices.append_array([a - N, a, b, b, b - N, a - N])


static func tail_plates(base):
	for i in 5:
		var t := i / 4.
		_plate(base, -.512 - i * .286, .323 - .61 * t, .862 - .632 * t, 1 if i % 2 else -1)


static func tail_tip(tip):
	for side in [-1., 1.]:
		for j in 2:
			var base := Vector3(side * .045, .041 + j * .019, -.766 - j * .396)
			tip.tube(
				[base, base + Vector3(side * .282, .122, -.132), base + Vector3(side * .607, .19, -.327)],
				[.117, .079, .015],
				Color("cdbb95"),
				12
			)


static func face(animal):
	var head := Sculpt.new()
	var gaze := Clay.new()
	var detail := Clay.new()
	var eye := Vector3(.213, .064, .152)
	var upper := Color("563d2e")
	var nose := Vector3(.124, .023, .583)
	var jaw := [
		Vector4(-.236, -.014, .064, .068),
		Vector4(-.095, .008, .202, .176),
		Vector4(.126, .01, .226, .213),
		Vector4(.329, -.037, .178, .18),
		Vector4(.52, -.062, .154, .111),
		Vector4(.673, -.106, .106, .084),
		Vector4(.738, -.143, .007, .011)
	]
	if animal.kind == Wilds.PARA:
		# The crest is a long backwards extension of the top of the skull.
		head.contour(
			[
				Vector4(-1.28, .733, .012, .008),
				Vector4(-1.199, .736, .113, .119),
				Vector4(-.851, .636, .105, .139),
				Vector4(-.348, .462, .127, .163),
				Vector4(-.023, .304, .196, .177),
				Vector4(.237, .153, .213, .169),
				Vector4(.383, .002, .159, .123)
			],
			Color("b45735"),
			animal.spot,
			Color("e6ab59"),
			22,
			3
		)
		eye = Vector3(.238, .099, .144)
		nose = Vector3(.148, .035, .578)
		jaw = [
			Vector4(-.306, .038, .074, .093),
			Vector4(-.133, .071, .213, .226),
			Vector4(.101, .038, .258, .275),
			Vector4(.347, -.033, .214, .238),
			Vector4(.562, -.106, .172, .143),
			Vector4(.688, -.158, .143, .103),
			Vector4(.786, -.172, .066, .038)
		]
		head.ball(Vector3(0, -.156, .821), Vector3(.244, .094, .197), upper, Vector3(.112, 0, 0))
		head.ball(Vector3(0, -.239, .793), Vector3(.188, .053, .165), animal.ivory)
	elif animal.kind == Wilds.TURTLE:
		eye = Vector3(.221, .038, .193)
		nose = Vector3(.095, .045, .515)
		jaw = [
			Vector4(-.22, 0, .117, .134),
			Vector4(.002, .03, .194, .187),
			Vector4(.165, -.012, .238, .193),
			Vector4(.352, -.058, .191, .155),
			Vector4(.494, -.082, .124, .133),
			Vector4(.58, -.118, .018, .012)
		]
		head.contour(
			[Vector4(.321, -.041, .177, .094), Vector4(.501, -.02, .124, .082), Vector4(.628, -.18, .024, .029)],
			Color("967e5a"),
			animal.ivory,
			upper,
			16
		)
	else:
		head.ball(Vector3(0, -.117, .641), Vector3(.14, .08, .112), upper, Vector3(.216, 0, 0))
	head.contour(jaw, animal.skin, animal.ivory, animal.spot, 22, 3, .79)
	animal.eye_y = eye.y
	for side in [-1., 1.]:
		var e := eye * Vector3(side, 1, 1)
		var outward := Vector3(.921 * side, .044, .385)
		var rot := Vector3(0., side * 1.25, 0.)
		head.ball(e + Vector3.UP * .018, Vector3(.086, .065, .048), animal.skin, rot)
		gaze.ball(e + outward * .02, Vector3(.056, .048, .039), Color("402c22"), rot)
		gaze.ball(e + outward * .031, Vector3(.043, .039, .033), Color("c58036"), rot)
		gaze.ball(e + outward * .043, Vector3(.026, .033, .025), Color("161314"), rot)
		gaze.dot(e + outward * .066 + Vector3(0, .01, .005), .006, Color.WHITE)
		detail.dot(nose * Vector3(side, 1, 1), .025, Color("352b22"))
		if animal.kind == Wilds.TURTLE:
			detail.tube(
				[
					Vector3(.172 * side, -.089, .347),
					Vector3(.102 * side, -.123, .505),
					Vector3(.017 * side, -.158, .579)
				],
				[.006, .009, .002],
				Color("312519"),
				6
			)
		else:
			detail.tube(
				[
					Vector3(.191 * side, -.099, .321),
					Vector3(.153 * side, -.151, .534),
					Vector3(.128 * side, -.189, .684)
				],
				[.004, .009, .003],
				Color("473123"),
				6
			)
	head.attach_skin(animal.head)
	detail.attach(animal.head)
	gaze.attach(animal.eyes)


static func turtle(animal):
	animal.base_y = .656
	animal.head.position = Vector3(0, .026, 1.653)
	animal.head.scale *= 1.27
	var armor := Sculpt.new()
	armor.contour(
		[
			Vector4(-1.731, -.05, .13, .039),
			Vector4(-1.25, .018, .814, .306),
			Vector4(-.607, .066, 1.162, .442),
			Vector4(.087, .101, 1.21, .494),
			Vector4(.687, .08, 1.073, .429),
			Vector4(1.139, -.01, .668, .294),
			Vector4(1.396, -.059, .288, .154)
		],
		Color("506652"),
		Color("c7b784"),
		Color("284849"),
		32
	)
	armor.tube(
		[Vector3(0, 0, .855), Vector3(0, 0, 1.343), Vector3(0, .04, 1.772)],
		[.331, .242, .223],
		animal.skin,
		20,
		.878,
		animal.ivory
	)
	# Longitudinal ridges of the leathery carapace.
	for stripe in range(-3, 4):
		var x := stripe * .274
		var y := sqrt(1. - x * x)
		armor.tube(
			[
				Vector3(.41 * x, .133 * y, -1.482),
				Vector3(x, .393 * y, -1.029),
				Vector3(x * 1.17, .533 * y, -.563),
				Vector3(x * 1.21, .584 * y, .087),
				Vector3(x * 1.073, .508 * y, .687),
				Vector3(x * .69, .289 * y, 1.101)
			],
			[.017, .035, .049, .052, .031, .008],
			Color("69755a"),
			8,
			.748
		)
	armor.attach_skin(animal.torso)
	for fore in [1., -1.]:
		for s in [-1., 1.]:
			var fin := Sculpt.new()
			fin.tube(
				[
					Vector3.ZERO,
					Vector3(s * .312, -.08, .08),
					Vector3(s * .82, -.203, .097),
					Vector3(s * 1.276, -.332, -.176),
					Vector3(s * 1.801, -.374, -.639),
					Vector3(s * 1.999, -.387, -.973)
				],
				[.191, .277, .296, .248, .154, .012],
				animal.skin,
				18,
				.289,
				animal.spot
			)
			var paddle := fin.attach_skin(animal.torso, Vector3(.741 * s, -.126, .791 * fore))
			if fore < 0:
				paddle.scale = Vector3(.48, .78, .851)
				paddle.rotation.y = s * .62
			animal.limbs.append(paddle)
