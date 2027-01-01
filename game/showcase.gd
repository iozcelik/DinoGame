extends "res://game/island.gd"

# A small clearing lit with the same materials and animated character rig as
# the islands. The model can be turned without changing the saved selection.
var model
var angle := 0.
var spin := .0


func display(profile, id: int, aspect: float):
	mode = Catalog.FRIENDS[id].mode
	zone = 2 if mode == Biome.SEA else 0
	submerged = mode == Biome.SEA
	survey.prepare(zone)
	_surface()
	plants = Vegetation.new(self)
	rolls.seed = 41921
	var center := Atlas.SPAWN
	sun.rotation_degrees = Vector3(-37, -29, 0)
	var view := Camera3D.new()
	view.fov = 31.4
	view.far = 139.
	add_child(view)
	for n in range(-9, 10):
		var p := center + Vector2(n * 4.39, -18. + cos(n * 1.34) * 3.61)
		plants.place("cliff", p, 1., plants.stone, Vector3(2.082, 1.277 + sin(n) * .536, 2.6))
		if not submerged:
			plants.place("pine" if n % 2 else "crown", p, 1.271 + cos(n * 1.621) * .427)
			plants.place("ridge", p + Vector2(0, -33), 4.73, plants.stone, Vector3(1.914, 1.624, 1.279))
			plants.place("fern", p + Vector2(0, 6.), rolls.randf_range(.892, 1.689))
		else:
			plants.place("coral", p + Vector2(0., 6.), 1.641)
	for s in [-1., 1.]:
		for j in 14:
			var p := center + Vector2(s * rolls.randf_range(4.867, 8.09), 2.771 - j * 1.106)
			plants.place("coral" if submerged else "cycad", p, rolls.randf_range(.84, 1.706))
			plants.place("rock", p + Vector2(s * 2., -1.), rolls.randf_range(.712, 2.726), plants.stone)
			if j in [3, 9]:
				plants.place("kelp" if submerged else "fern", p + Vector2(s, -1.), 1.518)
	for i in 49:
		var p := center + Vector2(rolls.randf_range(-8., 8.), rolls.randf_range(-9., -4.))
		plants.place("kelp" if submerged else "grass", p, rolls.randf_range(.41, 1.794), Color("819654"))
	plants.finish()
	model = Friend.new(id, profile.paints[id], profile.hats[id])
	add_child(model)
	model.position = xyz(center)
	if mode == Biome.AIR:
		model.position.y += .863
	if submerged:
		model.position.y += .408
	angle = -.518 if mode == Biome.AIR else -1.133
	model.rotation.y = angle
	var bounds := preload("res://game/specimen.gd").measure(model)
	var offset: Vector3 = model.basis * bounds.get_center()
	var focus: Vector3 = model.position + Vector3(clampf(offset.x,-1.,1.),offset.y,0.)
	var distance := maxf(10.5,maxf(bounds.size.y * 2.986, bounds.size.z * 2.749 / aspect))
	if id < Catalog.ABILITIES.size():
		var y: float = [2.112, 1.303, 1.143, 1.37, 1.03, 1.024][id]
		focus = model.position + Vector3([.341, .217, -.16, .493, .082, .374][id], y, 0)
		distance = [12.95, 12.672, 10.981, 11.552, 11.233, 10.913][id]
	distance *= maxf(1., 1.324 / aspect)
	view.look_at_from_position(focus + Vector3(0, 1.878 if mode != Biome.AIR else 4.11, distance), focus)
	var patch := Props.make(self, "shade", xyz(center) + Vector3.UP * .119, Color.WHITE)
	patch.basis = Basis(Quaternion(Vector3.UP, slope_at(center)))
	patch.scale = Vector3(2., 1., 1.16)
	set_calm(profile.reduced_motion)
	model.set_process(not calm)
	set_process(not calm)


func rotate_animal(dx: float):
	angle += dx * .009
	model.rotation.y = angle
	spin = 0.


func _process(dt):
	elapsed += dt
	spin = move_toward(spin, 1., .331 * dt)
	model.rotation.y = angle + sin(elapsed * .713) * .148 * spin
