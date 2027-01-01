extends RefCounted

# Segments use the same foot placement solver as the original six animals.
# For the small bipeds the high ankle, thin shank and folded inner digit
# stay separate from the thigh, even while trotting or crouching.
const Sculpt = preload("res://game/skin.gd")
const Guide = preload("res://game/bestiary.gd")
const S = Guide.Species
const G = Guide.Group
const CLAW := Color("483a2d")


static func hind(a, side: float, width: float):
	var id: int = a.kind
	var skin: Color = a.skin
	var robust: bool = a.group == G.HUNTER or id == S.THERIZINOSAURUS
	var radius := clampf(width * .62, .159, .374)
	var hip := Vector3(width * .774 * side, .027, -.348)
	var ankle := clampf(a.base_y * (.254 if robust else .32), .33, .622)
	var reach: float = a.base_y + hip.y - ankle
	var upper := reach * .61
	var lower := reach * (.68 if robust else .727)
	var m := Sculpt.new()
	m.ball(Vector3(0, -upper * .329, -.046), Vector3(radius, upper * .819, radius * 1.4), skin, Vector3(.14, 0, 0), 18)
	m.tube(
		[Vector3(0, .11, -.031), Vector3(0, -upper * .48, 0), Vector3(0, -upper, 0)],
		[radius * .891, radius * .95, radius * .61],
		skin,
		14,
		1.172
	)
	m.dot(Vector3(0, -upper, 0), radius * .65, skin, 14)
	if id in [S.OVIRAPTOR, S.DEINONYCHUS, S.THERIZINOSAURUS, S.YUTYRANNUS, S.GALLIMIMUS]:
		for i in 7:
			var t := i / 6.
			var root := Vector3(side * radius * .69, -.053 - t * upper * .598, -radius * .46)
			m.rod(root, root + Vector3(.063 * side, -.233, -radius * 1.076), .102, .006, skin.lerp(a.spot, .23), 7)
	var thigh := m.attach_skin(a.torso, hip)
	m = Sculpt.new()
	var shank := skin.darkened(.089)
	m.tube(
		[Vector3.ZERO, Vector3(0, -lower * .316, -.043), Vector3(0, -lower * .802, -.011), Vector3(0, -lower, 0)],
		[radius * .594, radius * .642, radius * .306, radius * .355],
		shank,
		14
	)
	var shin := m.attach_skin(thigh, Vector3(0, -upper, 0))
	m = Sculpt.new()
	var heel := Vector3(0, -ankle + radius * .285, .137)
	var horn := skin.lerp(CLAW, .311)
	m.dot(Vector3.ZERO, radius * .389, shank, 12)
	m.tube([Vector3.ZERO, heel * .565, heel], [radius * .36, radius * .29, radius * .34], horn, 12)
	m.ball(heel, Vector3(radius * .434, radius * .29, radius * .478), horn, Vector3.ZERO, 12)
	for i in range(-1, 2):
		var x := side * i
		var toe := heel + Vector3(.173 * x, -.032, .412 - absf(x) * .094)
		var joint := heel.lerp(toe, .379)
		var raised := i == -1 and id in [S.DEINONYCHUS, S.VELOCIRAPTOR]
		if raised:
			toe.y += .201
		var r := radius * .217
		m.tube([heel, joint, toe], [r, r * 1.03, r * .669], horn, 9)
		if raised:
			m.tube(
				[
					toe,
					toe + Vector3(0, .087, .079),
					toe + Vector3(0, .082, .156),
					toe + Vector3(0, .006, .213),
					toe + Vector3(0, -.139, .242)
				],
				[.067, .067, .052, .038, .005],
				CLAW,
				10,
				1.21
			)
		else:
			m.tube(
				[toe, toe + Vector3(.028 * x, .011, .059), toe + Vector3(.061 * x, -.014, .123)],
				[r * .767, r * .602, .004],
				CLAW,
				9
			)
	var paw := m.attach_skin(shin, Vector3(0, -lower, 0))
	a.legs.append(
		{
			"thigh": thigh,
			"shin": shin,
			"paw": paw,
			"fore": false,
			"side": side,
			"upper": upper,
			"lower": lower,
			"reach": reach,
			"bend": 1.
		}
	)


static func arm(a, side: float, width: float):
	var id: int = a.kind
	var skin: Color = a.skin
	var m := Sculpt.new()
	var size := 1.
	match id:
		S.CARNOTAURUS:
			size = .326
		S.GIGANOTOSAURUS, S.CERATOSAURUS:
			size = .701
		S.BARYONYX, S.THERIZINOSAURUS:
			size = 1.387
		S.SPINOSAURUS:
			size = 1.112
		S.PACHYCEPHALOSAURUS, S.PSITTACOSAURUS:
			size = .737
	var elbow := Vector3(.123 * side, -.411, -.19) * size
	var wrist := Vector3(.095 * side, -.659, .195) * size
	if id == S.THERIZINOSAURUS:
		elbow.z += .089
		wrist = Vector3(.25 * side, -.469, .54)
	var r := width * .266 * minf(1., size * 1.24)
	m.tube(
		[Vector3(0, .071, 0), elbow * .5, elbow, elbow.lerp(wrist, .397), wrist],
		[r * 1.168, r * 1.242, r * .802, r * .892, r * .536],
		skin,
		12
	)
	m.ball(wrist, Vector3(r * .628, r * .736, r * .832), skin, Vector3(.69, 0, 0), 12)
	for i in range(-1, 2):
		var p := wrist + Vector3(0, i * r * .442, 0)
		var tip := p + Vector3(-.046 * side, -.125 - i * .036, .134 + i * .043) * size
		m.rod(p, tip, r * .313, r * .191, skin, 8)
		var length := .134 * size
		if id == S.THERIZINOSAURUS:
			length = .957 - absf(i) * .117
		elif id == S.BARYONYX and i == 1:
			length = .448
		var v := Vector3(0, .223 * i, 1.) * length
		m.tube(
			[
				tip,
				tip + .357 * v + Vector3(0, .04, 0),
				tip + .701 * v + Vector3(0, -length * .132, 0),
				tip + v + Vector3(0, -length * .479, 0)
			],
			[r * .209, r * .198, r * .145, .005],
			CLAW.lerp(a.ivory, .32),
			9,
			1.493
		)
	if id in [S.DEINONYCHUS, S.VELOCIRAPTOR, S.OVIRAPTOR, S.GALLIMIMUS, S.THERIZINOSAURUS]:
		for i in 12:
			var t := i / 11.
			var root := elbow.lerp(wrist, t) + Vector3(side * r * .42, 0, 0)
			var end := root + Vector3(side * .165, -.323 - t * .247, -.483 + t * .244)
			m.tube([root, root.lerp(end, .592), end], [.057, .062, .006], a.spot.lerp(a.skin, t * .684), 7)
	a.limbs.append(
		m.attach_skin(a.torso, Vector3(width * side * .751, .123 if id == S.THERIZINOSAURUS else -.075, .57))
	)


static func _fan(m, a, start: Vector3, end: Vector3, sweep: Vector3, change: Vector3, count: int):
	for i in count:
		var t := i / float(count - 1)
		var p := start.lerp(end, t)
		var vector := sweep + t * change
		var tint: Color = a.spot.lerp(a.accent, .176 + .276 * sin(PI * t) + .087 * (i % 2))
		m.tube([p, p + vector * .34, p + vector * .728, p + vector], [.059, .095, .068, .005], tint, 8, .316)
		m.rod(p + Vector3(0, .018, 0), p + vector * .823 + Vector3(0, .02, 0), .015, .004, tint.lightened(.12), 6)


# Microraptor. The outer primaries are animated at the wrist, the rear
# flight feathers run from the knee to the toes and stay behind the arms.
static func wings(a, side: float):
	var inner := Sculpt.new()
	var wrist := Vector3(1.196 * side, .036, .165)
	inner.tube([Vector3.ZERO, Vector3(.496 * side, .04, -.077), wrist], [.191, .14, .082], a.skin, 14)
	_fan(inner, a, Vector3.ZERO, wrist, Vector3(side * .103, 0, -.812), Vector3(side * .477, 0, -.078), 14)
	var arm_root := inner.attach_skin(a.torso, Vector3(.226 * side, .03, .482))
	a.limbs.append(arm_root)
	var outer := Sculpt.new()
	var hand := Vector3(side * .559, 0, -.033)
	outer.rod(Vector3.ZERO, hand, .082, .045, a.skin)
	_fan(outer, a, Vector3.ZERO, hand, Vector3(side * .51, -.035, -.897), Vector3(side * .472, .04, .762), 11)
	for i in 3:
		outer.rod(hand, hand + Vector3(side * .177, 0, .066 + i * .07), .032, .008, CLAW)
	a.tips.append(outer.attach_skin(arm_root, wrist))
	var rear := Sculpt.new()
	var knee := Vector3(side * .456, -.239, -.181)
	var heel := Vector3(side * .859, -.248, -.805)
	rear.tube([Vector3.ZERO, knee, heel], [.199, .128, .056], a.skin, 12)
	_fan(rear, a, knee, heel, Vector3(-.051 * side, -.012, -.838), Vector3(side * .38, .023, -.044), 9)
	for i in 3:
		rear.rod(heel, heel + Vector3(side * .059 * i, -.048, -.313 + .021 * i), .041, .004, CLAW)
	a.hindwings.append(rear.attach_skin(a.torso, Vector3(side * .17, -.034, -.405)))
