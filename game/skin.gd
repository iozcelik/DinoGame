extends "res://game/clay.gd"

# Sweep elliptical cross sections from tail to nose. Profiles are (z, y,
# half width, half depth). The spine's normal follows bends in the neck.
const HIDE = preload("res://game/skin.gdshader")
static var hide_material: ShaderMaterial


static func skin_material() -> ShaderMaterial:
	if not hide_material:
		hide_material = ShaderMaterial.new()
		hide_material.shader = HIDE
		hide_material.set_shader_parameter("atlas", preload("res://art/surfaces.png"))
	return hide_material


func attach_skin(parent: Node, at := Vector3.ZERO) -> MeshInstance3D:
	var instance := attach(parent, at)
	instance.material_override = skin_material()
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	return instance


func contour(
	profile: Array,
	base: Color,
	belly: Color,
	top: Color,
	n := 22,
	subdivisions := 3,
	mottling := 1.0,
	planes: Array = []
):
	var start := vertices.size()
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
		if not planes.is_empty():
			# Through a broad shoulder the sweep would otherwise fold where
			# the neck bends more tightly than the radius of the ribcage.
			var j := mini(i / subdivisions, planes.size() - 2)
			var t := float(i - j * subdivisions) / subdivisions
			var pitch := lerpf(planes[j], planes[j + 1], t)
			up = Vector3(0., cos(pitch), -sin(pitch))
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
			var ripple := sin(z * 8.1 + y * 3.3 + sin(z * 7.1)) * 0.071
			var color := base.lerp(belly, smoothstep(0.17, 0.68, -y + ripple * 0.42))
			var scale_factor := sin(z * 10.73 + sin(z * 4.83) + y * 2.75)
			var stripe := smoothstep(0.29, 0.84, y + ripple + scale_factor * 0.29)
			color = color.lerp(top, stripe * mottling)
			var band := smoothstep(0.4, 0.92, cos(z * 12.8 - y * 2.7 + 0.6 * sin(y * 4.3 + z * 7.8)))
			color = color.lerp(top, band * mottling * smoothstep(-0.33, 0.66, y + ripple) * 0.76)
			vertices.push_back(v)
			normals.push_back((normal - tangent * slope).normalized())
			colors.push_back(color)
			if i > 0:
				var a0 := offset + j
				var b0 := offset + (j + 1) % n
				indices.append_array([a0 - n, a0, b0, b0, b0 - n, a0 - n])
	if planes.is_empty():
		return
	# This surface is not orthogonal to the spine. Estimate the true normal
	# with centred differences on the finished rings (including their seam).
	for row in rings.size():
		for j in n:
			var k := start + row * n + j
			var u := vertices[k + n if row + 1 < rings.size() else k] - vertices[k - n if row > 0 else k]
			var v := vertices[start + row * n + (j + 1) % n] - vertices[start + row * n + posmod(j - 1, n)]
			normals[k] = v.cross(u).normalized()
