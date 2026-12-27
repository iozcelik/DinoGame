extends "res://game/clay.gd"

# Sweep elliptical cross sections from tail to nose. Profiles are (z, y,
# half width, half depth). The spine's normal follows bends in the neck.
const HIDE = preload("res://game/skin.gdshader")
static var hide_material: ShaderMaterial


static func skin_material() -> ShaderMaterial:
	if not hide_material:
		hide_material = ShaderMaterial.new()
		hide_material.shader = HIDE
	return hide_material


func attach_skin(parent: Node, at := Vector3.ZERO) -> MeshInstance3D:
	var instance := attach(parent, at)
	instance.material_override = skin_material()
	return instance


func contour(profile: Array, base: Color, belly: Color, top: Color, n := 22, subdivisions := 3, mottling := 1.0):
	var rings: Array[Vector4] = []
	for i in profile.size() - 1:
		var a: Vector4 = profile[maxi(0, i - 1)]
		var b: Vector4 = profile[i]
		var c: Vector4 = profile[i + 1]
		var d: Vector4 = profile[mini(profile.size() - 1, i + 2)]
		for k in subdivisions:
			var t := float(k) / subdivisions
			rings.append(
				b + 0.5 * t * ((c - a) + t * ((2.0 * a - 5.0 * b + 4.0 * c - d) + t * (3.0 * (b - c) + d - a)))
			)
	rings.append(profile.back())
	for i in rings.size():
		var before := rings[maxi(0, i - 1)]
		var after := rings[mini(rings.size() - 1, i + 1)]
		var point := rings[i]
		var dir := Vector3(0.0, after.y - before.y, after.x - before.x)
		var distance := maxf(0.00001, dir.length())
		var tangent := dir / distance
		var up := Vector3(0.0, tangent.z, -tangent.y)
		var origin := Vector3(0.0, point.y, point.x)
		var offset := vertices.size()
		var width := maxf(0.002, point.z)
		var depth := maxf(0.002, point.w)
		var z := point.x + point.y * 0.65
		for j in n:
			var a := float(j) * TAU / n
			var x := cos(a)
			var y := sin(a)
			var v := origin + Vector3.RIGHT * width * x + up * depth * y
			var slope := ((after.z - before.z) * x * x + (after.w - before.w) * y * y) / distance
			var normal := (Vector3.RIGHT * (x / width) + up * (y / depth)).normalized()
			var ripple := sin(z * 9.7 + y * 3.3 + sin(z * 7.1)) * 0.11
			var color := base.lerp(belly, smoothstep(0.17, 0.68, -y + ripple * 0.42))
			var scale_factor := sin(z * 13.73 + sin(z * 4.83) + y * 1.75)
			var stripe := smoothstep(0.29, 0.84, y + ripple + scale_factor * 0.29)
			color = color.lerp(top, stripe * mottling)
			if y > 0.0 and y < 0.81 and cos(z * 15.4 - y * 2.7) > 0.59:
				color = color.lerp(top.lightened(0.22), 0.47 * mottling)
			vertices.push_back(v)
			normals.push_back((normal - tangent * slope).normalized())
			colors.push_back(color)
			if i > 0:
				var a0 := offset + j
				var b0 := offset + (j + 1) % n
				indices.append_array([a0 - n, a0, b0, b0, b0 - n, a0 - n])
