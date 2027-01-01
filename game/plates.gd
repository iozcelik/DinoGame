extends RefCounted

# Attach the armour to the cross sections of the animal's own back. Tail
# ornaments are split at the joint so the club, spikes and fan turn with it.
const Guide = preload("res://game/bestiary.gd")
const Visitors = preload("res://game/visitors.gd")
const S = Guide.Species
const G = Guide.Group
const BONE := Color("c8b58a")


static func _section(rings: Array, z: float) -> Vector4:
	for i in range(1, rings.size()):
		var next: Vector4 = rings[i]
		if z <= next.x:
			var prev: Vector4 = rings[i - 1]
			return prev.lerp(next, clampf(inverse_lerp(prev.x, next.x, z), 0., 1.))
	return rings.back()


static func _ridge(rings: Array, z: float, angle := 0.) -> Vector3:
	var s := _section(rings, z)
	return Vector3(s.z * sin(angle), s.y + s.w * cos(angle), z)


static func _sail(a, m, rings: Array):
	var h: Array = {
		S.SPINOSAURUS: [.02, .536, 1.137, 1.445, 1.344, 1.415, 1.395, 1.135, .643, .315, .026],
		S.ACROCANTHOSAURUS: [.024, .223, .348, .398, .429, .395, .373, .31, .264, .168, .019],
		S.OURANOSAURUS: [.034, .246, .397, .603, .807, .922, 1.001, .932, .722, .327, .021]
	}[a.kind]
	var fin := []
	var planes := []
	var broad: bool = a.kind == S.ACROCANTHOSAURUS
	for i in h.size():
		var z := -1.272 + i * .237
		var root := _ridge(rings, z)
		var height: float = h[i]
		fin.append(
			Vector4(
				z, root.y + height * .43 - .129, (.143 if broad else .081) * (.551 + height * .35), height * .572 + .175
			)
		)
		planes.append(0.)
	var start: int = m.vertices.size()
	m.contour(fin, a.skin, a.spot, a.accent, 14, 4, .979, planes)
	for i in range(start, m.vertices.size()):
		var v: Vector3 = m.vertices[i]
		var stripe := smoothstep(-.1, .973, cos(24.5 * v.z - .416 * v.y))
		m.colors[i] = m.colors[i].lerp(a.spot, stripe * .23)


static func _scutes(a, m, rings):
	var id: int = a.kind
	var rows := 3 if id == S.SALTASAURUS else 4
	var columns := 11 if id in [S.EUOPLOCEPHALUS, S.SCELIDOSAURUS] else 8
	for side in [-1., 1.]:
		for j in rows:
			for i in columns:
				var t := (i + .425 * (j % 2)) / columns
				var z := -1.081 + t * 2.339
				var angle: float = (.154 + .301 * j) * side
				var p := _ridge(rings, z, angle)
				var normal := Vector3(sin(angle), cos(angle), 0)
				var size := (.923 + .124 * sin(i * 2.645 + j * 4.03)) * (1. - .256 * absf(t - .5))
				var r := (.133 if id != S.SALTASAURUS else .084) * size
				var tint: Color = a.spot.lerp(a.accent, .163 + .172 * sin(i * 2.765 + j))
				m.ball(p - normal * .049, Vector3(r, r * .866, r * 1.391), tint, Vector3(0, 0, -angle), 10)
				if id in [S.EDMONTONIA, S.SAUROPELTA] and j == 3 and i >= 4:
					var forward := .487 if id == S.EDMONTONIA else -.122
					var spine := normal * (.673 + .113 * (i - 4)) + Vector3(0, .27, forward)
					m.rod(p - normal * .11, p + spine, .173, .009, tint.lerp(BONE, .564), 12)
				elif id != S.SALTASAURUS:
					var h := .228 if id == S.SCELIDOSAURUS else .139
					var spike := normal * h * size + Vector3(0, 0, -.157)
					m.rod(p - normal * .06, p + spike, r * .775, .01, tint.lightened(.081), 7)


static func back(a, m, rings: Array):
	var id: int = a.kind
	match id:
		S.SPINOSAURUS, S.ACROCANTHOSAURUS, S.OURANOSAURUS:
			_sail(a, m, rings)
		S.KENTROSAURUS, S.HUAYANGOSAURUS:
			for i in 9:
				var z := 1.315 - i * .281
				var top := _ridge(rings, z)
				if id == S.KENTROSAURUS and i > 4:
					for side in [-1., 1.]:
						m.rod(
							top + Vector3(.106 * side, -.126, 0),
							top + Vector3(.38 * side, .363 + i * .047, -.282),
							.119,
							.008,
							BONE
						)
				else:
					Visitors._plate(m, z, top.y - .078, .405 + .326 * sin(i * .41), 1 if i % 2 else -1)
			for side in [-1., 1.]:
				var p := _ridge(rings, .643, side * 1.064)
				m.rod(p * .84, p + Vector3(side * .711, .251, -.21), .159, .012, BONE)
		S.AMARGASAURUS:
			for i in 16:
				var t := i / 15.
				var z := -.979 + 3.747 * t
				var p := _ridge(rings, z)
				var h := .181 + .926 * smoothstep(.061, .726, t) * (1. - .61 * smoothstep(.791, 1., t))
				for side in [-1., 1.]:
					var start := p + Vector3(side * .081, -.096, 0)
					m.rod(
						start,
						start + Vector3(side * (.055 + h * .18), h, -h * .442),
						.079,
						.009,
						a.accent.lerp(BONE, .359)
					)
		S.ANKYLOSAURUS, S.EUOPLOCEPHALUS, S.EDMONTONIA, S.SAUROPELTA, S.SCELIDOSAURUS, S.SALTASAURUS:
			_scutes(a, m, rings)
		S.YUTYRANNUS, S.SINOSAUROPTERYX, S.THERIZINOSAURUS, S.OVIRAPTOR:
			for j in range(-2, 3):
				for i in 19:
					var z := -1.011 + .124 * i + .026 * j
					var root := _ridge(rings, z, .377 * j)
					var dir := Vector3(.043 * j, .131 - absf(j) * .041, -.288)
					var tint: Color = a.spot.lerp(a.skin, .231 * absf(j) + .093 * (i % 2))
					m.rod(root - Vector3(0, .059, 0), root + dir, .073, .006, tint, 7)
		S.CERATOSAURUS, S.CARNOTAURUS:
			for j in range(-1, 2):
				for i in 17:
					var root := _ridge(rings, -1.026 + .133 * i, j * .658)
					m.dot(root, .05 + .01 * sin(i * 1.24), a.spot.lerp(a.skin, .435), 8)


static func _bands(a, m, length: float):
	for i in m.vertices.size():
		var t: float = m.vertices[i].z / length
		var f := smoothstep(-.61, .55, cos(t * TAU * 9.579))
		m.colors[i] = a.accent.lerp(a.spot, f * .889)


static func tail_base(a, m, length: float, r: float, fall: float):
	var id: int = a.kind
	if id == S.SINOSAUROPTERYX:
		_bands(a, m, length)
	if id in [S.SPINOSAURUS, S.ACROCANTHOSAURUS]:
		var h := .387 if id == S.SPINOSAURUS else .185
		m.contour(
			[
				Vector4(-length * .54, fall + .054, .058, h * (1.004 if id == S.SPINOSAURUS else .737)),
				Vector4(-length * .378, fall * .73 + .173, .075, h * 1.039),
				Vector4(-length * .211, fall * .277 + .246, .091, h * .965),
				Vector4(.093, .217, .072, h * .869)
			],
			a.skin,
			a.skin,
			a.spot,
			10
		)
	if a.group == G.ARMOR or id == S.PSITTACOSAURUS:
		for i in 7:
			var t := (i + .27) / 7.
			var p := Vector3(0, fall * t + r * (1. - .554 * t), -length * .542 * t)
			for side in [-1., 1.]:
				if id in [S.KENTROSAURUS, S.HUAYANGOSAURUS]:
					if i % 2 == 0:
						var outward := Vector3(side * (.39 + t * .348), .726 - t * .41, -.298)
						m.rod(p - Vector3(0, .119, 0), p + outward, .114, .011, BONE)
				elif id == S.PSITTACOSAURUS:
					m.rod(p - Vector3(0, .063, 0), p + Vector3(side * .079, .341, -.269), .027, .006, a.spot, 7)
				else:
					m.rod(
						p + Vector3(side * .109, -.134, 0),
						p + Vector3(side * .321, .062, -.195),
						.12 - t * .052,
						.008,
						a.spot.lerp(a.accent, .39),
						8
					)


static func tail_tip(a, m, length: float):
	match a.kind:
		S.SINOSAUROPTERYX:
			_bands(a, m, length)
		S.SPINOSAURUS:
			m.contour(
				[
					Vector4(-length * .49, .073, .008, .015),
					Vector4(-length * .412, .071, .034, .199),
					Vector4(-length * .242, .091, .048, .311),
					Vector4(-length * .112, .046, .061, .38),
					Vector4(.008, .049, .061, .39),
					Vector4(.137, .082, .042, .333)
				],
				a.skin,
				a.ivory,
				a.spot,
				14
			)
		S.KENTROSAURUS, S.HUAYANGOSAURUS:
			Visitors.tail_tip(m)
		S.ANKYLOSAURUS, S.EUOPLOCEPHALUS:
			var center := Vector3(0, .037, -length * .427)
			for side in [-1., 1.]:
				var r := .251 if a.kind == S.ANKYLOSAURUS else .195
				m.ball(
					center + Vector3(side * .152, 0, 0),
					Vector3(r, .199, .364),
					a.spot.lerp(BONE, .397),
					Vector3(0, .153 * side, 0),
					16
				)
			m.ball(center + Vector3(0, .023, -.213), Vector3(.211, .168, .203), BONE.darkened(.191))
		S.MICRORAPTOR, S.OVIRAPTOR, S.VELOCIRAPTOR, S.DEINONYCHUS:
			var radius := .51 if a.kind in [S.MICRORAPTOR, S.OVIRAPTOR] else .179
			for i in range(-6, 7):
				var t := i / 6.
				var start := Vector3(0, .037, -length * .275)
				var end := Vector3(t * radius, .103 - t * t * .062, -length * .565 + t * t * .202)
				m.tube(
					[start, start.lerp(end, .578), end],
					[.047, .085, .004],
					a.spot.lerp(a.accent, .143 * (i % 2 + 1)),
					8,
					.38
				)
