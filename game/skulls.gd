extends RefCounted

# Head profiles are in joint-local space, nose toward +Z. Horns, crests,
# bill, nostrils and the eye ridge are rigid parts of the upper skull.
const Hide = preload("res://game/skin.gd")
const Clay = preload("res://game/clay.gd")
const Lower = preload("res://game/mandible.gd")
const Guide = preload("res://game/bestiary.gd")
const S = Guide.Species
const G = Guide.Group
const KERATIN := Color("bfaa80")
const BILL := Color("584536")


static func build(a):
	var upper := Hide.new()
	var lower := Lower.new()
	var gaze := Clay.new()
	var id: int = a.kind
	var skin: Color = a.skin
	var dark: Color = a.spot
	var accent: Color = a.accent
	var length := .8
	var width := .26
	var depth := .25
	var brow := .20
	var tip := .095
	var down := .109
	var iris := .041
	var duck := false
	var hook := false
	match a.group:
		G.HUNTER:
			# Length of the snout, breadth across cheeks, skull depth and
			# nasal ridge. The two spinosaurs have a narrow expanded rosette.
			var dims: Vector4 = {
				S.ALLOSAURUS: Vector4(1.032, .317, .338, .196),
				S.CARNOTAURUS: Vector4(.744, .365, .421, .243),
				S.SPINOSAURUS: Vector4(1.61, .251, .261, .114),
				S.BARYONYX: Vector4(1.392, .263, .259, .127),
				S.GIGANOTOSAURUS: Vector4(1.277, .344, .39, .225),
				S.DILOPHOSAURUS: Vector4(1.104, .265, .299, .164),
				S.CERATOSAURUS: Vector4(.948, .32, .337, .192),
				S.ACROCANTHOSAURUS: Vector4(1.132, .319, .353, .218),
				S.YUTYRANNUS: Vector4(.978, .316, .313, .162)
			}[id]
			length = dims.x
			width = dims.y
			depth = dims.z
			brow = dims.w
			tip = width * .44
			down = .084
		G.RUNNER:
			length = .95 if id in [S.VELOCIRAPTOR, S.COMPSOGNATHUS, S.COELOPHYSIS] else .823
			width = .237
			depth = .237
			brow = .136
			iris = .042
			if id in [S.OVIRAPTOR, S.THERIZINOSAURUS]:
				hook = true
				length = .535 if id == S.OVIRAPTOR else .68
				depth = .304
				brow = .213
			elif id == S.GALLIMIMUS:
				duck = true
				length = .84
				tip = .16
			elif id in [S.MICRORAPTOR, S.SINOSAUROPTERYX]:
				length = .631
		G.NECK:
			var blunt := id in [S.CAMARASAURUS, S.ARGENTINOSAURUS, S.SALTASAURUS]
			length = .683 if blunt else .927
			depth = .358 if blunt else .264
			width = .301 if blunt else .255
			tip = .182 if blunt else .146
			brow = .222 if blunt else .121
			down = .177
		G.ARMOR:
			width = .42 if id in [S.ANKYLOSAURUS, S.EUOPLOCEPHALUS] else .335
			length = .701
			depth = .222
			brow = .125
			hook = true
		G.FRILL:
			width = .339
			depth = .309
			brow = .229
			hook = true
			length = .756
			if id == S.PSITTACOSAURUS:
				length = .552
				depth = .342
			else:
				_frill(upper, a)
		G.BEAK:
			length = .997
			width = .274
			depth = .298
			down = .176
			tip = .202
			brow = .12
			duck = true
		G.DOME:
			length = .664
			width = .309
			depth = .288
			hook = true
	var profile := [
		Vector4(-.339, .012, .083, .086),
		Vector4(-.167, .028, width * .86, depth * .841),
		Vector4(.06, .025, width, depth),
		Vector4(length * .336, .005, width * .91, depth * .854),
		Vector4(length * .622, -.055, width * .758, brow),
		Vector4(length * .849, -down * .89, lerpf(width, tip, .69), brow * .756),
		Vector4(length * .96, -down, tip, brow * .602),
		Vector4(length, -down, .007, .018)
	]
	if id in [S.SPINOSAURUS, S.BARYONYX]:
		profile[3] = Vector4(length * .278, -.025, .164, .151)
		profile[4] = Vector4(length * .588, -.096, .117, brow * .83)
		profile[5] = Vector4(length * .789, -.092, .12, brow * .721)
		profile[6] = Vector4(length * .913, -.117, .148, .111)
		profile.insert(7, Vector4(length * .982, -.112, .093, .095))
		upper.ball(Vector3(0, .244, .199), Vector3(.048, .115, .198), accent, Vector3(.48, 0, 0))
	elif id == S.DILOPHOSAURUS:
		profile[5].y += .028
		profile[5].w *= .75
	elif id == S.CAMARASAURUS:
		profile[3].w += .042
		profile[4].w += .059
		profile[5].w += .056
		profile[6].w += .031
	elif id == S.PACHYRHINOSAURUS:
		upper.ball(Vector3(0, .218, .398), Vector3(.304, .203, .227), KERATIN.lerp(dark, .27), Vector3(.349, 0, 0))
	lower.snout(upper, profile, a)
	a.snout = Vector2(length - .027, -down - .043)
	if duck:
		var w := .197 if id == S.GALLIMIMUS else .283
		upper.ball(Vector3(0, -down + .008, length), Vector3(w, .069, .216), BILL, Vector3(.07, 0, 0))
		lower.ball(Vector3(0, -down - .077, length), Vector3(w * .814, .043, .18), KERATIN.darkened(.181))
		a.snout = Vector2(length + .147, -down - .052)
	elif hook:
		upper.contour(
			[
				Vector4(length - .19, -down + .082, .169, .067),
				Vector4(length - .062, -down + .066, .158, .093),
				Vector4(length + .04, -down + .034, .108, .068),
				Vector4(length + .09, -down - .009, .068, .043),
				Vector4(length + .127, -down - .108, .003, .003)
			],
			BILL,
			KERATIN,
			BILL,
			18,
			3,
			.2,
			[0., 0., 0., 0., 0.]
		)
		lower.ball(Vector3(0, -down - .081, length - .041), Vector3(.129, .066, .121), KERATIN.darkened(.28))
		a.snout = Vector2(length + .073, -down - .035)
	_crown(upper, a, length, width, depth)
	var eye_height := .046 + depth * .171
	a.eye_y = eye_height
	for side in [-1., 1.]:
		var e := Vector3(side * (width * .934 - .027), eye_height, .117)
		var out := Vector3(side * .925, .158, .351)
		var rot := Vector3(.0, side * 1.243, 0)
		# A hollow, a brow and three nested surfaces keep the eye recessed.
		upper.ball(e - out * .012, Vector3(.103, .096, .059), dark.lerp(skin, .43), rot, 16)
		upper.ball(e + Vector3(-side * .018, .063, .025), Vector3(.133, .049, .072), skin, rot, 16)
		gaze.ball(e + out * .035, Vector3(1.44, 1.23, .93) * iris, dark.darkened(.69), rot, 14)
		gaze.ball(e + out * .049, Vector3(1.18, 1.008, .761) * iris, Color("cf9144"), rot, 14)
		gaze.ball(e + out * .059, Vector3(.717, .77, .604) * iris, Color("171512"), rot, 14)
		gaze.dot(e + out * (.061 + .54 * iris) + Vector3(0, .011, .009), iris * .147, Color("fff4d5"), 8)
		var point: Vector4 = profile[4 if id in [S.SPINOSAURUS, S.BARYONYX] else 5]
		var nose := Vector3(point.z * .884 * side, point.y + point.w * .437, point.x)
		upper.ball(nose, Vector3(.02, .022, .041), dark.darkened(.665), Vector3(.13, -.23 * side, .27 * side), 12)
	upper.attach_skin(a.head)
	lower.mount(a)
	gaze.attach(a.eyes)


static func _horn(m, p: Vector3, axis: Vector3, girth: float, shade: Color, lean := .082):
	m.tube(
		[p, p + axis * .38, p + axis * .757 + Vector3.BACK * lean * .375, p + axis + Vector3.BACK * lean],
		[girth, girth * .753, girth * .314, .005],
		shade,
		12
	)


static func _frill(m, a):
	var id: int = a.kind
	var scale := Vector3(.712, .629, .142)
	if id == S.PROTOCERATOPS:
		scale = Vector3(.623, .557, .117)
	elif id == S.CHASMOSAURUS:
		scale = Vector3(.86, .797, .136)
	elif id == S.PACHYRHINOSAURUS:
		scale = Vector3(.856, .587, .175)
	var center := Vector3(0, .194, -.33)
	var accent: Color = a.accent
	var tilt := Vector3(-.389, 0, 0)
	m.ball(center, scale, a.spot, tilt, 28)
	m.ball(center + Vector3(.0, .019, .048), scale * Vector3(.925, .919, .997), a.skin, tilt, 24)
	for side in [-1., 1.]:
		var patch := center + Vector3(scale.x * side * .488, .213, .033)
		var breadth := .318 if id == S.CHASMOSAURUS else .221
		var d := Vector3(breadth, scale.y * .49, .082)
		m.ball(patch, d, a.spot, tilt, 18)
		m.ball(patch + Vector3(0, .009, .027), d * Vector3(.821, .813, .881), accent, tilt, 16)
		m.ball(patch + Vector3(0, .013, .049), d * Vector3(.442, .619, .784), a.skin, tilt, 12)
		var cheek := Vector3(.216 * side, -.078, -.083)
		_horn(m, cheek, Vector3(.283 * side, -.123, -.142), .091, a.skin)
		for j in 7:
			var theta := .178 + j * .296
			var u := sin(theta)
			var v := cos(theta)
			if id == S.CHASMOSAURUS:
				u = pow(u, .648)
				v = sign(v) * pow(absf(v), .716)
			var rim := center + Vector3(scale.x * u * side, scale.y * v * .891, -.377 * scale.y * v)
			if id == S.CHASMOSAURUS:
				m.ball(rim, Vector3(.206, .173, .162), a.skin, tilt, 14)
			m.ball(rim, Vector3(.091, .114, .086), a.skin.lerp(KERATIN, .47), tilt, 10)
			if id == S.STYRACOSAURUS and j < 3:
				_horn(m, rim, Vector3(side * (.114 + j * .14), .422 - .111 * j, -.732 + j * .083), .126, KERATIN, -.117)
			if id == S.CENTROSAURUS and j == 0:
				_horn(m, rim, Vector3(.142 * side, .04, .282), .111, KERATIN, .17)
			if id == S.PACHYRHINOSAURUS and j == 2:
				_horn(m, rim, Vector3(-.18 * side, .277, -.171), .124, KERATIN)
		if id in [S.CHASMOSAURUS, S.CENTROSAURUS]:
			_horn(m, Vector3(.234 * side, .211, .075), Vector3(side * .056, .259, .174), .107, KERATIN)
	if id in [S.CENTROSAURUS, S.STYRACOSAURUS, S.CHASMOSAURUS]:
		var h := .289 if id == S.CHASMOSAURUS else (.779 if id == S.STYRACOSAURUS else .685)
		_horn(m, Vector3(0, .094, .469), Vector3(0, h, .151), .127, KERATIN, -.134 if id == S.CENTROSAURUS else .09)


static func _crown(m, a, length: float, width: float, depth: float):
	var id: int = a.kind
	var accent: Color = a.accent
	var ridge: Color = a.spot.lerp(a.skin, .37)
	var brow := Vector3(0, depth * .798, .128)
	match id:
		S.DILOPHOSAURUS:
			for s in [-1., 1.]:
				m.ball(Vector3(s * .102, .323, .291), Vector3(.051, .267, .504), accent, Vector3(.456, 0, 0), 22)
				m.ball(
					Vector3(s * .107, .294, .261),
					Vector3(.058, .192, .436),
					accent.lightened(.272),
					Vector3(.451, 0, 0),
					18
				)
		S.CARNOTAURUS, S.ALLOSAURUS:
			var big := id == S.CARNOTAURUS
			for s in [-1., 1.]:
				var rise := Vector3(s * .446, .308, -.097) if big else Vector3(s * .121, .209, .074)
				_horn(m, brow + Vector3(.213 * s, -.04, .019), rise, .15 if big else .096, KERATIN if big else accent)
		S.CERATOSAURUS:
			_horn(m, Vector3(0, .076, .598), Vector3(0, .308, -.079), .11, accent)
		S.GIGANOTOSAURUS, S.ACROCANTHOSAURUS, S.YUTYRANNUS, S.BARYONYX:
			for s in [-1., 1.]:
				m.tube(
					[
						Vector3(.146 * s, depth * .811, -.152),
						Vector3(.224 * s, depth * .897, .116),
						Vector3(.182 * s, depth * .67, length * .41)
					],
					[.047, .086, .022],
					accent.lerp(ridge, .554),
					12
				)
		S.OVIRAPTOR:
			m.ball(Vector3(0, .27, .154), Vector3(.101, .184, .207), accent, Vector3(.425, 0, 0), 19)
		S.CORYTHOSAURUS:
			m.ball(Vector3(0, .342, -.031), Vector3(.158, .395, .502), accent, Vector3(.373, 0, 0), 24)
			m.ball(
				Vector3(0, .302, -.019), Vector3(.178, .297, .398), accent.lerp(a.ivory, .489), Vector3(.373, 0, 0), 20
			)
		S.LAMBEOSAURUS:
			m.ball(Vector3(0, .414, .074), Vector3(.134, .363, .264), accent, Vector3(.422, 0, 0), 22)
			m.tube(
				[Vector3(0, .253, .149), Vector3(0, .373, -.212), Vector3(0, .424, -.774)],
				[.176, .097, .018],
				accent,
				18
			)
		S.EDMONTOSAURUS:
			m.ball(Vector3(0, .312, -.011), Vector3(.128, .111, .201), accent, Vector3(.104, 0, 0))
		S.MAIASAURA:
			m.ball(Vector3(0, .283, .197), Vector3(.194, .097, .142), accent, Vector3(.38, 0, 0))
		S.PACHYCEPHALOSAURUS:
			m.ball(Vector3(0, .207, -.013), Vector3(.397, .329, .343), accent, Vector3.ZERO, 26)
			for j in range(-6, 7):
				var rim := Vector3(.351 * sin(j * .246), .213, -.047 - .261 * cos(j * .246))
				_horn(m, rim, Vector3(rim.x * .27, .064, -.163), .072, KERATIN)
		S.PSITTACOSAURUS:
			for s in [-1., 1.]:
				_horn(m, Vector3(.265 * s, -.064, .005), Vector3(.26 * s, .033, -.135), .09, a.skin)
	if a.group == G.ARMOR:
		for s in [-1., 1.]:
			for j in 2:
				_horn(
					m, Vector3(.278 * s, .119 - .206 * j, -.059), Vector3(s * .244, .177 - .251 * j, -.326), .128, ridge
				)
		for j in range(-2, 3):
			m.ball(
				Vector3(j * .115, .236 - .014 * j * j, .023),
				Vector3(.09, .052, .135),
				accent.lerp(ridge, .52),
				Vector3.ZERO,
				10
			)
	if a.group == G.HUNTER:
		for s in [-1., 1.]:
			for j in 7:
				var u := float(j) / 7.
				var z := length * (.375 + .432 * u)
				var x := width * (.823 - .29 * u)
				if id in [S.SPINOSAURUS, S.BARYONYX]:
					x = .134 - .041 * u
				m.dot(Vector3(s * x, -.017 - u * .084, z), .012, ridge.darkened(.24), 6)
