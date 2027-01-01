extends RefCounted

# All weights are relative to the current gait. A sprint can lead into a
# call without resetting stride, and a sleeping animal still breathes.
const Book = preload("res://game/catalog.gd")
const Wilds = preload("res://game/wilds.gd")
const Kind = Book.Friend
const GAP := [.043, .061, .113, .136, .045, .125, .034, .045, .041]
const ATTACK := ["Yer dalgası", "Kanat rüzgârı", "Su halkası", "Kükreme", "Boynuz hamlesi", "Kuyruk dalgası"]

var draw := 0.
var strike := 0.
var guard := 0.
var chew := 0.
var sip := 0.
var sleep := 0.
var sprint := 0.


static func move_name(a) -> String:
	if a.group == Book.G.ARMOR or a.kind == Book.S.PARASAUROLOPHUS:
		return "Kuyruk dalgası" if a.group == Book.G.ARMOR else "Ses dalgası"
	if a.group == Book.G.DOME or a.group == Book.G.BEAK:
		return "Baş hamlesi"
	if a.style == Kind.POFUDUK and a.kind not in [Kind.POFUDUK,Book.S.CENTROSAURUS,Book.S.CHASMOSAURUS,Book.S.STYRACOSAURUS]:
		return "Güçlü itiş"
	return ATTACK[a.style]


func attack(t: float):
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
	if kind == Kind.BONCUK:
		# Lift the snout, then throw the head forward with the call.
		a.torso.rotation.x += .13 * draw - .17 * strike
		a.head.rotation.x -= .144 * strike
	elif kind in [Kind.POFUDUK, Wilds.PARA]:
		a.head.rotation.x += .371 * draw - .242 * strike
		a.torso.rotation.x += .149 * draw - .19 * strike
	elif kind in [Kind.MINNOS, Wilds.STEGO]:
		a.torso.rotation.x += .134 * strike - .125 * draw
		a.head.rotation.x += .237 * strike
		a.torso.position.y -= .112 * strike
	elif kind == Kind.KANAT:
		a.torso.rotation.x += .19 * strike - .17 * draw
		a.torso.position.y += .193 * strike
	else:
		a.torso.rotation.y += .383 * draw - .361 * strike
		a.head.rotation.y += .245 * strike
		a.torso.rotation.z += .212 * strike
	if a.tail:
		var sweep := (.791 if kind in [Kind.MAVIS, Wilds.STEGO] else .24) * (strike - draw)
		a.tail.rotation.y += sweep + sleep * .372
		a.end_tail.rotation.y += sweep * .67 + sleep * .581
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


func wings(a, i: int, side: float):
	a.limbs[i].rotation.z += side * (.579 * draw - .671 * strike)
	a.tips[i].rotation.z += side * (.317 * draw - .391 * strike)
	a.limbs[i].rotation.z = lerpf(a.limbs[i].rotation.z, side * .746, sleep)
	a.tips[i].rotation.z = lerpf(a.tips[i].rotation.z, -side * 1.943, sleep)
	a.limbs[i].rotation.y = side * (sleep * .881 + guard * .472)


func fins(a, i: int, side: float):
	a.limbs[i].rotation.y += side * (.527 * strike - .351 * draw)
	a.limbs[i].rotation.z = lerpf(a.limbs[i].rotation.z, -side * .227, sleep)
	a.limbs[i].rotation.x += .227 * guard
