extends RefCounted

# Model units deliberately normalise scale for play. Physical measurements
# are in bestiary.gd. +Z faces the snout, Y=0 at the soles in the home pose.
const Sculpt = preload("res://game/skin.gd")
const Skulls = preload("res://game/skulls.gd")
const Legs = preload("res://game/limbs.gd")
const Plates = preload("res://game/plates.gd")
const Guide = preload("res://game/bestiary.gd")
const S = Guide.Species
const G = Guide.Group

# Hip height, rib half-width/depth, head joint Y/Z, skull scale, tail length.
# The joint is relative to the ribs. Distinct silhouettes share gait solvers.
const FORMS := {
	S.ALLOSAURUS: [1.897, .529, .614, .463, 1.793, 1., 3.192],
	S.CARNOTAURUS: [1.986, .559, .634, .792, 1.536, 1., 3.224],
	S.SPINOSAURUS: [1.499, .514, .586, .294, 2.276, .93, 3.493],
	S.BARYONYX: [1.831, .499, .561, .433, 2.023, .923, 3.129],
	S.GIGANOTOSAURUS: [2.017, .614, .703, .512, 1.917, 1., 3.342],
	S.DILOPHOSAURUS: [1.817, .448, .558, .837, 1.882, .964, 3.029],
	S.CERATOSAURUS: [1.872, .532, .668, .579, 1.681, 1.056, 3.061],
	S.ACROCANTHOSAURUS: [1.934, .573, .659, .521, 1.832, 1.014, 3.227],
	S.YUTYRANNUS: [1.939, .578, .691, .731, 1.783, .977, 3.119],
	S.VELOCIRAPTOR: [1.476, .355, .421, .479, 1.531, .823, 3.097],
	S.DEINONYCHUS: [1.707, .444, .512, .717, 1.663, .941, 2.988],
	S.MICRORAPTOR: [1.288, .316, .323, .187, 1.253, .732, 2.469],
	S.SINOSAUROPTERYX: [1.361, .337, .416, .444, 1.523, .801, 3.667],
	S.OVIRAPTOR: [1.671, .426, .537, 1.026, 1.461, .903, 1.886],
	S.GALLIMIMUS: [2.091, .456, .578, 1.421, 1.693, .666, 2.927],
	S.THERIZINOSAURUS: [1.873, .673, .811, 1.872, 1.581, .76, 2.097],
	S.COMPSOGNATHUS: [1.401, .309, .385, .632, 1.552, .751, 3.403],
	S.COELOPHYSIS: [1.776, .367, .436, .922, 1.817, .843, 3.187],
	S.DIPLODOCUS: [1.399, .594, .623, .788, 3.736, .577, 4.618],
	S.APATOSAURUS: [1.455, .717, .763, 1.577, 2.94, .66, 3.664],
	S.AMARGASAURUS: [1.406, .623, .698, .891, 2.893, .648, 3.452],
	S.ARGENTINOSAURUS: [1.599, .747, .833, 2.394, 3.216, .661, 3.673],
	S.CAMARASAURUS: [1.54, .694, .774, 1.998, 2.47, .893, 3.074],
	S.MAMENCHISAURUS: [1.406, .612, .649, 2.566, 4.313, .626, 2.947],
	S.SALTASAURUS: [1.358, .691, .685, 1.245, 2.714, .763, 2.938],
	S.KENTROSAURUS: [1.219, .594, .672, -.204, 1.832, .747, 2.977],
	S.HUAYANGOSAURUS: [1.257, .616, .723, -.153, 1.802, .844, 2.964],
	S.ANKYLOSAURUS: [.977, .895, .557, -.064, 1.583, 1.141, 2.519],
	S.EUOPLOCEPHALUS: [.932, .854, .524, -.074, 1.602, 1.037, 2.506],
	S.EDMONTONIA: [1.091, .817, .607, -.173, 1.684, 1.04, 2.374],
	S.SAUROPELTA: [1.048, .797, .58, -.181, 1.794, .938, 2.995],
	S.SCELIDOSAURUS: [1.128, .627, .624, .023, 1.741, .846, 2.436],
	S.STYRACOSAURUS: [1.211, .697, .692, .252, 1.449, 1.188, 1.987],
	S.CENTROSAURUS: [1.193, .633, .619, .274, 1.528, 1.103, 1.69],
	S.PROTOCERATOPS: [1.039, .557, .586, .199, 1.425, 1.121, 1.741],
	S.CHASMOSAURUS: [1.276, .671, .691, .239, 1.514, 1.214, 1.76],
	S.PACHYRHINOSAURUS: [1.243, .707, .727, .29, 1.463, 1.215, 1.892],
	S.PSITTACOSAURUS: [1.508, .464, .549, .481, 1.367, 1.047, 2.375],
	S.IGUANODON: [1.543, .616, .672, .616, 1.899, .932, 2.943],
	S.OURANOSAURUS: [1.418, .549, .635, .454, 1.95, .917, 2.984],
	S.CORYTHOSAURUS: [1.531, .589, .708, 1.162, 1.819, .981, 2.784],
	S.EDMONTOSAURUS: [1.498, .646, .7, .834, 1.949, 1.073, 3.079],
	S.LAMBEOSAURUS: [1.505, .566, .676, 1.154, 1.749, .96, 2.868],
	S.MAIASAURA: [1.426, .579, .642, .939, 1.818, .961, 2.716],
	S.PACHYCEPHALOSAURUS: [1.764, .526, .654, .761, 1.698, .991, 2.437]
}


static func build(a):
	var id: int = a.kind
	var form: Array = FORMS[id]
	a.base_y = form[0]
	var width: float = form[1]
	var depth: float = form[2]
	var y: float = form[3]
	var z: float = form[4]
	var scale: float = form[5]
	a.head.position = Vector3(0, y, z)
	a.head.scale = Vector3.ONE * scale
	var r := width * (.573 if a.group == G.FRILL else .72)
	if a.group == G.ARMOR:
		r = .374
	var pelvis := .127 if a.group in [G.NECK, G.BEAK, G.ARMOR] else .039
	var chest := .0
	if a.group == G.BEAK or id in [S.IGUANODON, S.KENTROSAURUS, S.HUAYANGOSAURUS]:
		chest = -.086
	elif id == S.THERIZINOSAURUS:
		chest = .351
		pelvis = -.092
	var rings := [
		Vector4(-1.317, pelvis, r * .633, r * .689),
		Vector4(-1.089, pelvis, r * 1.016, r * 1.042),
		Vector4(-.742, pelvis, width * .849, depth * .853),
		Vector4(-.349, pelvis, width * .943, depth * .989),
		Vector4(.076, .028, width, depth),
		Vector4(.491, chest, width * .922, depth * .953),
	]
	var planes := [0., 0., 0., 0., 0., 0.]
	if a.group == G.NECK:
		# Smooth long neck with a broad shoulder and a narrow head joint.
		var thick := id in [S.APATOSAURUS, S.CAMARASAURUS, S.ARGENTINOSAURUS]
		var muscle := .324 if thick else .23
		var pitch := atan2(y, z - .92)
		rings.append_array(
			[
				Vector4(.862, .043, width * .725, depth * .757),
				Vector4(1.161, .129 + y * .058, muscle * 1.263, muscle * 1.328),
				Vector4(1.17 + (z - 1.17) * .324, y * .371, muscle, muscle * 1.057),
				Vector4(1.17 + (z - 1.17) * .777, y * .871, muscle * .669, muscle * .719),
				Vector4(z - .177, y - .035, scale * .183, scale * .179),
				Vector4(z + .047, y, scale * .147, scale * .148)
			]
		)
		planes.append_array([.116, pitch * .665, pitch, pitch, .26, 0.])
	else:
		var wide: bool = a.group == G.FRILL or a.group == G.ARMOR
		var neck := .29 if wide else .179
		if a.group == G.HUNTER:
			neck = .282 if id not in [S.SPINOSAURUS, S.BARYONYX] else .217
		if a.group == G.RUNNER:
			neck = .159 * scale
		var steep := y > .858
		var q := .672 if wide else .573
		var blend := .229 if steep else .106
		var mid := (.768 + z) * .5
		if steep:
			mid -= .076
		rings.append_array(
			[
				Vector4(.779, chest + y * blend, width * q, depth * (q + .079)),
				Vector4(mid, chest * .69 + y * .487, neck * 1.17, neck * 1.264),
				Vector4(z - .242, y * .91, neck * .861, neck * .936),
				Vector4(z + .036, y, neck * .703, neck * .758)
			]
		)
		var pitch := atan2(y - chest, z - .562)
		planes.append_array([pitch * .32, pitch * .728, pitch * .691, .0])
	var body := Sculpt.new()
	body.contour(rings, a.skin, a.ivory, a.spot, 24, 3, 1., planes)
	Plates.back(a, body, rings)
	body.attach_skin(a.torso)
	a._tail(Vector3(0, pelvis, -1.081), form[6], r)
	Skulls.build(a)
	for side in [-1., 1.]:
		if id == S.MICRORAPTOR:
			Legs.wings(a, side)
		elif a.biped:
			Legs.hind(a, side, width)
			Legs.arm(a, side, width)
		else:
			for end in [1., -1.]:
				a._leg(end, side)


static func shoulder(a, fore: bool) -> Vector4:
	var form: Array = FORMS[a.kind]
	var width: float = form[1]
	var w := width * (.694 if fore else .719)
	var y := -.047 if fore else .119
	var z := .655 if fore else -.602
	var r := width * (.331 if fore else .421)
	if a.group == G.NECK:
		w = width * .72
		y = .008 if fore else .092
		r = width * (.407 if fore else .456)
	elif a.group == G.ARMOR:
		w = width * .716
		r = minf(r, .24 if fore else .298)
	elif a.group == G.BEAK:
		y = -.19 if fore else .117
		r = width * (.286 if fore else .494)
	return Vector4(w, y, z, r)


static func crown_offset(a, item: int) -> Vector3:
	if item == 1:
		return Vector3(0, a.eye_y - .117, 0)
	match a.kind:
		S.DILOPHOSAURUS, S.LAMBEOSAURUS, S.CORYTHOSAURUS, S.OVIRAPTOR, S.PACHYCEPHALOSAURUS:
			return Vector3(0, .277, -.029)
		S.CARNOTAURUS, S.THERIZINOSAURUS:
			return Vector3(0, .14, 0)
	if a.group == G.FRILL and a.kind != S.PSITTACOSAURUS:
		return Vector3(0, .207, .217)
	if a.group == G.NECK:
		return Vector3(0, .033, .102)
	return Vector3(0, -.041, .036)
