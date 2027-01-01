extends RefCounted

# All weights are relative to the current gait. A sprint can lead into a
# call without resetting stride, and a sleeping animal still breathes.
const Book = preload("res://game/catalog.gd")
const Wilds = preload("res://game/wilds.gd")
const Kind = Book.Friend
const GAP := [.043, .061, .113, .136, .045, .125, .034, .045, .041]
const Pose = Book.Moves.Pose
const Arc = Book.Moves.Arc
var phase := 0.

var draw := 0.
var strike := 0.
var guard := 0.
var chew := 0.
var sip := 0.
var sleep := 0.
var sprint := 0.


static func move_name(a) -> String:
	return Book.FRIENDS[a.kind].attack


func attack(t: float):
	phase = t
	draw = smoothstep(.0, .135, t) * (1. - smoothstep(.135, .276, t))
	strike = smoothstep(.117, .282, t) * (1. - smoothstep(.315, .674, t))


func pose(a, browse: float):
	var kind: int = a.kind if a.kind <= Wilds.TURTLE else a.style
	if a.group == Book.G.ARMOR:
		kind = Wilds.STEGO
	var breath := .012 * (1. + sin(a.clock * 2.03))
	var bite := .5 + .5 * cos(14.4 * a.clock)
	var gape: float = GAP[kind] + breath + .134 * browse + .027 * a.motion + .127 * a.mood
	# The jaw pivots below the ear. Breathing always leaves a little space
	# between the upper and lower rows, including after a bite.
	gape += chew * (.072 + .226 * bite) + sip * (.061 + .036 * sin(7.3 * a.clock))
	gape += strike * (.394 if kind in [Kind.BONCUK, Kind.MAVIS] else .213) + .084 * draw
	if a.exertion > 0. and Book.FRIENDS[a.kind].icon in ["call", "family", "egg"]:
		gape += .095 * a.exertion * (.5 + .5 * sin(a.clock * 7.))
	a.jaw.rotation.x = lerpf(gape, GAP[kind] * .85 + breath * .48, sleep)
	if draw + strike + guard + chew + sip + sleep + sprint <= .0001:
		return
	var land: bool = a.mode == Book.Habitat.LAND
	var tuck := .141 * draw + .15 * guard
	var dip := (.148 + .071 * bite) * chew + .261 * sip
	var roll := .065 * sin(a.clock * 4.37) * chew
	a.torso.position.y -= tuck + dip * .39
	a.torso.rotation.x += .104 * sprint + dip * .65 + .156 * guard
	a.head.rotation.x += dip + .064 * sprint - .164 * draw
	a.head.rotation.y *= 1. - .7 * maxf(strike, sleep)
	a.head.rotation.z += roll
	if strike + draw > 0.:
		_strike(a)
	if a.tail:
		a.tail.rotation.y += sleep * .372
		a.end_tail.rotation.y += sleep * .581
		a.tail.rotation.x += .096 * sprint
	if sleep > 0.:
		var drop: float = minf(.924, a.base_y * .44) if land else .47
		a.torso.position.y -= sleep * (drop - .025 * sin(a.clock * 1.56))
		a.torso.rotation.x += (.084 if land else .052) * sleep
		a.head.rotation.x += .303 * sleep
		a.head.rotation.y += .428 * sleep
		a.head.rotation.z += .142 * sleep
		a.eyes.scale.y = lerpf(a.eyes.scale.y, .018, sleep)
		a.eyes.position.y = (1. - a.eyes.scale.y) * a.eye_y


func talent(a, weight: float):
	var icon: String = Book.FRIENDS[a.kind].icon
	var t: float = a.clock
	var stride: float = a.motion
	match icon:
		"scent":
			a.head.rotation.x -= (.134 + .067 * cos(t * 9.2)) * weight
			a.head.rotation.y += sin(t * 2.95) * weight * .231
			a.torso.rotation.x -= (.104 - stride * .125) * weight
		"neck", "frond":
			a.torso.rotation.x -= .189 * weight
			a.head.rotation.x -= .204 * weight
			a.torso.rotation.y += .104 * weight * sin(t * 1.8)
		"push", "shield", "land":
			a.torso.rotation.x += .155 * weight
			a.head.rotation.x += .302 * weight
		"eye", "compass", "family", "call", "egg":
			a.head.rotation.x -= .219 * weight
			a.head.rotation.y += .326 * sin(2.6 * t) * weight
		"rush", "jump", "track":
			a.torso.rotation.x += (.115 + stride * .056) * weight
			a.head.rotation.x -= .161 * weight
			a.head.rotation.y *= 1. - weight * .74
		"meal", "drop":
			a.torso.rotation.x += .129 * weight
			a.head.rotation.x += (.189 + .115 * sin(t * 5.36)) * weight
		"sun", "moon":
			a.head.rotation.x -= .158 * weight
			a.torso.rotation.z += .085 * sin(t * 2.31) * weight
		"target", "fluke":
			a.torso.rotation.y += .184 * sin(t * 3.73) * weight
			a.head.rotation.y -= .164 * sin(t * 3.73) * weight
		"glide", "dive", "scallop":
			a.torso.rotation.z += .162 * sin(t * 2.35) * weight


# Pose the actual bones instead of translating a flat sprite. The torso,
# jaw and second tail joint return to the gait pass every frame.
func _strike(a):
	var method: Dictionary = Book.FRIENDS[a.kind]
	var side := -1. if method.arc in [Arc.CROSS, Arc.HOOK, Arc.FOUR] else 1.
	var swing := (strike - .86 * draw) * side
	var after := strike * sin(phase * 15. - 2.4)
	var sweep := .22 * swing
	match method.pose:
		Pose.CALL:
			if method.arc == Arc.PULSE:
				a.torso.rotation.x += .176 * strike - .063 * draw
				a.head.rotation.x -= .118 * strike
			elif method.arc == Arc.PAIR:
				a.head.rotation.y += .197 * after
				a.head.rotation.x -= .095 * strike
			else:
				a.torso.rotation.x += .15 * draw - .143 * strike
				a.head.rotation.x -= .178 * strike + .046 * after
			a.jaw.rotation.x += .073 * after
		Pose.HORN, Pose.NOSE, Pose.DOME:
			var dip := .47 if method.pose == Pose.HORN else .3
			a.torso.rotation.x += .146 * draw - .132 * strike
			a.head.rotation.x += dip * draw - .18 * strike
			if method.pose == Pose.DOME:
				a.head.rotation.x += .335 * strike
				a.torso.position.y += .132 * after
			elif method.pose == Pose.NOSE:
				a.head.rotation.y += .313 * swing
		Pose.TAIL, Pose.CLUB:
			var club: bool = method.pose == Pose.CLUB
			sweep = (.89 if club else 1.04) * swing
			a.torso.rotation.y += .324 * swing
			a.head.rotation.y -= .391 * swing
			a.torso.rotation.z += .105 * swing
			if club and a.tail:
				a.tail.rotation.x += .21 * draw - .163 * strike
				a.end_tail.rotation.x += .143 * draw - .092 * strike
				a.torso.position.y -= .121 * strike
		Pose.STAMP:
			a.torso.rotation.x += .12 * strike - .131 * draw
			a.head.rotation.x += .207 * strike
			a.torso.position.y -= .134 * strike
		Pose.CREST, Pose.FRILL:
			a.head.rotation.y += .36 * swing + .12 * after
			a.head.rotation.x -= .251 * strike if method.pose == Pose.CREST else -.22 * strike
			a.torso.rotation.y += .16 * swing
		Pose.CLAW, Pose.FEATHER, Pose.SHOULDER:
			a.torso.rotation.y += .249 * swing
			a.torso.rotation.z += (.249 if method.pose == Pose.SHOULDER else .133) * swing
			a.torso.rotation.x += .11 * strike
			a.head.rotation.y -= .175 * swing
		Pose.WING, Pose.POUNCE:
			a.torso.rotation.x += .142 * strike - .178 * draw
			a.torso.position.y += (.171 if method.pose == Pose.WING else .278) * strike
			a.head.rotation.x -= .211 * strike
		Pose.KICK:
			a.torso.rotation.x -= .224 * strike
			a.torso.rotation.z += .127 * swing
			sweep = -.353 * swing
		Pose.NECK:
			a.torso.rotation.x += .106 * draw - .146 * strike
			a.torso.rotation.y += .159 * swing
			a.head.rotation.y += .222 * swing
			a.head.rotation.x += .188 * strike
		Pose.BEAK:
			if method.arc == Arc.HOOK:
				a.head.rotation.y += .391 * swing
			a.head.rotation.x += .297 * draw - .224 * strike + .17 * after
			a.torso.rotation.x += .135 * strike
			a.jaw.rotation.x += .071 * after
		Pose.BACK:
			a.torso.rotation.z += .213 * swing
			a.torso.rotation.x -= .149 * strike
			a.head.rotation.z -= .128 * swing
		Pose.FIN, Pose.SHELL:
			a.torso.rotation.y += .387 * draw - .36 * strike
			a.head.rotation.y += .247 * strike
			a.torso.rotation.z += (.531 if method.pose == Pose.SHELL else .212) * strike
	if a.tail:
		a.tail.rotation.y += sweep
		a.end_tail.rotation.y += sweep * .67


func arm(a, i: int):
	if a.kind == Book.S.THERIZINOSAURUS and a.exertion > 0.:
		a.limbs[i].rotation.x -= a.exertion * (.887 + .225 * sin(a.clock * 4.71 + i * PI))
	if not draw and not strike:
		return
	var method: Dictionary = Book.FRIENDS[a.kind]
	var side := -1. if i % 2 == 0 else 1.
	match method.pose:
		Pose.CLAW:
			if method.arc == Arc.FAN:
				a.limbs[i].rotation.x += -.98 * draw + .214 * strike
				a.limbs[i].rotation.z = side * .32 * strike
			elif method.arc != Arc.HOOK or i % 2 == 0:
				a.limbs[i].rotation.x += .44 * draw - .867 * strike
				a.limbs[i].rotation.z = side * (.45 * draw - .18 * strike)
		Pose.FEATHER:
			a.limbs[i].rotation.z = side * (.853 * strike - .134 * draw)
			a.limbs[i].rotation.x -= .311 * strike


func step(a, leg: Dictionary) -> Vector3:
	if draw + strike <= .0:
		return Vector3.ZERO
	var method: Dictionary = Book.FRIENDS[a.kind]
	if method.pose == Pose.CLAW and leg.fore and leg.side < 0.:
		# The Iguanodon raises its thumb while the other three feet stay planted.
		return Vector3(0, .28 * draw + .51 * strike, .39 * strike - .14 * draw)
	if method.pose == Pose.STAMP and leg.fore:
		var second: bool = leg.side > 0.
		if second and method.arc == Arc.FLOOR:
			return Vector3.ZERO
		var lift := draw if not second else strike
		return Vector3(.0, .316, .183) * lift
	if method.pose == Pose.KICK and leg.side < 0.:
		return Vector3(0, .245 * draw + .393 * strike, .644 * strike - .193 * draw)
	if method.pose == Pose.POUNCE:
		return Vector3(0, .428 * strike, .121 * strike)
	return Vector3.ZERO


func wings(a, i: int, side: float):
	if i < a.hindwings.size():
		# Microraptor spreads the hind feathers from the hip when braking.
		var spread: float = .264 * strike - .11 * draw + .104 * a.exertion
		a.hindwings[i].rotation = Vector3(.081 * strike, -side * spread, side * (.136 * strike - .44 * sleep))
	var scale := 1.22 if a.kind == Book.S.MICRORAPTOR else 1.
	a.limbs[i].rotation.z += side * (.579 * draw - .671 * strike) * scale
	a.tips[i].rotation.z += side * (.317 * draw - .391 * strike)
	a.limbs[i].rotation.z = lerpf(a.limbs[i].rotation.z, side * .746, sleep)
	a.tips[i].rotation.z = lerpf(a.tips[i].rotation.z, -side * 1.943, sleep)
	a.limbs[i].rotation.y = side * (sleep * .881 + guard * .472)


func fins(a, i: int, side: float):
	a.limbs[i].rotation.y += side * (.527 * strike - .351 * draw)
	a.limbs[i].rotation.z = lerpf(a.limbs[i].rotation.z, -side * .227, sleep)
	a.limbs[i].rotation.x += .227 * guard
