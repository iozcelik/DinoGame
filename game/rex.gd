extends "res://game/skin.gd"

# Coronal slices through the snout. Ordered from nape to snout.
# z, chin, corner of the mouth, crown, jowl radius, temple radius.
const SKULL := [
	[-0.47, -0.14, -0.05, 0.21, 0.172, 0.184],
	[-0.33, -0.33, -0.102, 0.375, 0.32, 0.341],
	[-0.19, -0.378, -0.117, 0.441, 0.388, 0.394],
	[-0.057, -0.355, -0.092, 0.45, 0.409, 0.397],
	[0.09, -0.333, -0.084, 0.431, 0.38, 0.376],
	[0.206, -0.346, -0.117, 0.391, 0.343, 0.338],
	[0.362, -0.337, -0.15, 0.308, 0.309, 0.256],
	[0.55, -0.34, -0.154, 0.27, 0.291, 0.233],
	[0.739, -0.342, -0.152, 0.25, 0.285, 0.229],
	[0.888, -0.317, -0.157, 0.221, 0.264, 0.213],
	[0.966, -0.286, -0.17, 0.167, 0.211, 0.17],
	[1.012, -0.232, -0.176, 0.087, 0.121, 0.11],
	[1.033, -0.20, -0.175, 0.026, 0.003, 0.004],
]
const EYE := Vector3(0.342, 0.209, 0.163)


func skull(base: Color, throat: Color, back: Color, lower_jaw):
	var high := base.lightened(0.101)
	var low := base.lerp(back, 0.63)
	var rows := []
	var shades := []
	# Intermediate sections smooth the transitions around the orbits and snout.
	for i in (SKULL.size() - 1) * 3 + 1:
		var a := mini(i / 3, SKULL.size() - 2)
		var t := (i - a * 3) / 3.0
		var row := PackedFloat32Array()
		for k in 6:
			row.append(
				cubic_interpolate(
					SKULL[a][k], SKULL[a + 1][k], SKULL[maxi(0, a - 1)][k], SKULL[mini(SKULL.size() - 1, a + 2)][k], t
				)
			)
		var z := row[0]
		var jaw := row[1]
		var lip := row[2]
		var depth := lip - jaw
		var height := row[3]
		var w := row[4]
		var temple := row[5]
		var orbit := exp(-pow((z - EYE.z) / .108, 2))
		var hollow := exp(-pow((z - .504) / .154, 2))
		var line := smoothstep(-.18, .023, z)
		var gap := base.lerp(Color("211f1b"), line)
		var lower := throat.lerp(base, .64)
		(
			rows
			. append(
				[
					Vector3(0, jaw, z),
					Vector3(w * .48, jaw + minf(.009, depth * .068), z),
					Vector3(w * .8, lerpf(jaw, lip, .17), z),
					Vector3(w * .927, lerpf(jaw, lip, .52), z),
					Vector3(w * .946, lip - minf(.026, depth * .31), z),
					Vector3(w * .922, lip - minf(.009, depth * .10), z),
					Vector3(w * .916, lip, z),
					Vector3(w * .991, lip + .009, z),
					Vector3(w, lip + .031, z),
					Vector3(w * .987, lerpf(lip, height, .184), z),
					Vector3(lerpf(w, temple, .45) - hollow * .024, lerpf(lip, height, .357), z),
					Vector3(temple + .016 - orbit * .033 - hollow * .023, lerpf(lip, height, .56), z),
					Vector3(temple - orbit * .043, lerpf(lip, height, .663), z),
					Vector3(temple * .963 + orbit * .017, lerpf(lip, height, .812), z),
					Vector3(temple * .822, lerpf(lip, height, .932), z),
					Vector3(temple * .46, height - .01, z),
					Vector3(0, height, z),
				]
			)
		)
		shades.append(
			[
				throat,
				throat,
				lower,
				base,
				lower,
				low,
				gap,
				gap,
				high,
				base,
				base.lerp(low, hollow),
				low,
				low.lerp(back, orbit),
				base,
				high,
				low,
				back
			]
		)
	for i in range(1, rows.size()):
		var edge: Vector3 = rows[i][6]
		lower_jaw.line_mouth(self, rows[i - 1][6], edge)
		if edge.z > .183 and edge.x > .073 and i % 2 == 1:
			lower_jaw.teeth(self, rows[i - 2][6], edge, .104)
	# Anchor the front pair one full slice behind the very tip.
	lower_jaw.tip_teeth(self, rows[-4][6])
	for s in [-1.0, 1.0]:
		var reflection := Vector3(s, 1, 1)
		for part in [lower_jaw, self]:
			var begin := 0 if part == lower_jaw else 6
			var finish: int = 7 if part == lower_jaw else rows[0].size()
			var count := finish - begin
			for i in rows.size():
				for j in range(begin, finish):
					var ahead: Vector3 = rows[mini(i + 1, rows.size() - 1)][j]
					var behind: Vector3 = rows[maxi(0, i - 1)][j]
					var top: Vector3 = rows[i][mini(j + 1, finish - 1)]
					var bottom: Vector3 = rows[i][maxi(0, j - 1)]
					if j == 0:
						bottom = top * Vector3(-1, 1, 1)
					elif j == rows[0].size() - 1:
						top = bottom * Vector3(-1, 1, 1)
					var idx: int = part.vertices.size()
					var point: Vector3 = rows[i][j]
					var normal := (top - bottom).cross(ahead - behind)
					if i == rows.size() - 1:
						# Join both sides of the nose along the same centre line.
						point.x = 0.
						normal.x = 0.
					part.vertices.append(point * reflection)
					part.normals.append(normal.normalized() * reflection)
					part.colors.append(shades[i][j])
					if j > begin and i > 0:
						# Reflect the winding along with the normals so the
						# two sides catch the same light at the centre line.
						var a := idx - count - 1
						if s > 0.:
							part.indices.append_array([a, idx, a + 1, a, idx - 1, idx])
						else:
							part.indices.append_array([a, a + 1, idx, a, idx, idx - 1])
		# Postorbital bosses, cheek and nasal ridges follow the skull, with small
		# keratin scales. Leave space for the lids on their own blink pivot.
		tube(
			[
				Vector3(s * .325, .288, -.112),
				Vector3(s * .365, .317, .037),
				Vector3(s * .348, .304, .147),
				Vector3(s * .304, .264, .252),
				Vector3(s * .218, .211, .388)
			],
			[.044, .081, .065, .04, .012],
			base,
			13,
			.89
		)
		tube(
			[
				Vector3(s * .353, -.024, -.032),
				Vector3(s * .369, .048, .023),
				Vector3(s * .347, .118, .092),
				Vector3(s * .309, .109, .217),
				Vector3(s * .259, .1, .293)
			],
			[.044, .047, .036, .019, .005],
			base,
			12
		)
		tube(
			[
				Vector3(s * .106, .268, .338),
				Vector3(s * .119, .259, .466),
				Vector3(s * .112, .241, .601),
				Vector3(s * .112, .222, .763),
				Vector3(s * .096, .158, .911)
			],
			[.028, .037, .031, .024, .011],
			base,
			11
		)
		ball(Vector3(s * .221, .11, .857), Vector3(.027, .037, .068), low, Vector3(.218, -s * .224, 0), 14)
		ball(Vector3(s * .236, .112, .858), Vector3(.019, .024, .054), Color("211d17"), Vector3(.218, -s * .224, 0), 14)
		for j in 10:
			var z := .287 + j * .069
			var x := .286 - .045 * sin(2.3 * (z - .512)) - .064 * smoothstep(.786, .99, z)
			var size := .008 + sin(2.17 * j) * .002
			dot(Vector3(x * s, -.085 + .012 * cos(j), z), size, low, 6)
