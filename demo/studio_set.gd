class_name AtmoluxStudioSet
extends RefCounted
## ATMOLUX's pieces on the shared demo kit's studio (LOOK_STUDIO, kit 15). Demo only.
##
## The 3D showcase and the Lite demo stand on the kit's photo studio: a dark glossy sweep, no
## shadows (blob shadows under the props). What this adds is what the light needs to come from
## and fall on: a window wall for the attic shafts, tree trunks for the canopy, a rock roof with
## a crack for the cave, a bright "surface" over the water, and the camera framing of the old
## stage (frame_shaft / frame_box / place_azimuth). The old attic / forest / cave / water
## stage is kept for the rooms playground in demo/room/ (AtmoluxRoomStage).

## The cave's crack: where its roof opens (world).
const CAVE_CRACK: Vector3 = Vector3(-2.9, 4.2, -1.6)
## The water surface of the UNDERWATER set (world y): the bright card the shafts come from and
## the bubbles pop at.
const WATER_SURFACE_Y: float = 4.6
## Camera: eye height, pitch and lens (PASS.md).
const EYE_HEIGHT: float = 1.6
const CAM_PITCH_DEG: float = 6.0
const CAM_FOV: float = 50.0
const BEAM_SHARE: float = 0.62
const THREE_AZIMUTH: float = 55.0
const THREE_DIST: float = 7.0
const CAM_CENTER_Y: float = 0.45
## The attic window wall, in the studio: a free-standing wall with its back to the cove.
const WALL_X: float = -4.6
const WALL_Z0: float = -5.0
const WALL_Z1: float = 4.0
const WALL_H: float = 3.7
const WINDOW_W: float = 1.1
const WINDOW_H: float = 1.0
const WINDOW_BOTTOM: float = 2.2
const WINDOW_Z: Array[float] = [-1.0, -3.7, 1.9]

var stage: AtmoluxDemoStage
var camera: Camera3D
var window_count: int = 1
var _theme: StringName = &"ATTIC"
var _holder: Node3D


func _init(kit_stage: AtmoluxDemoStage) -> void:
	stage = kit_stage
	camera = stage.ensure_camera()
	camera.fov = CAM_FOV


func get_theme_id() -> StringName:
	return _theme


## Clears the previous set and builds `theme`'s (the ids of the old stage, so a slot keeps naming
## its palette the same way).
func set_theme(id: StringName) -> void:
	_theme = id
	stage.clear_props()
	_holder = Node3D.new()
	_holder.name = "Set"
	stage.props.add_child(_holder)
	match id:
		&"ATTIC":
			_attic()
		&"FOREST_DUSK", &"FOREST_NIGHT", &"FOREST_AUTUMN":
			_forest()
		&"MEADOW_NOON":
			_meadow()
		&"CAVE":
			_cave()
		&"UNDERWATER":
			_underwater()
	stage.adopt(_holder)


func _mat(c: Color, rough: float = 1.0) -> ShaderMaterial:
	return stage.mat(c, rough, 0.0)


# ---------------------------------------------------------------- the sets

func _attic() -> void:
	var wall_m: ShaderMaterial = _mat(Color(0.2, 0.165, 0.13), 0.9)
	var wood: ShaderMaterial = _mat(Color(0.36, 0.26, 0.16), 0.8)
	var dark_wood: ShaderMaterial = _mat(Color(0.22, 0.15, 0.09), 0.8)
	var iron: ShaderMaterial = _mat(Color(0.12, 0.11, 0.1), 0.6)
	var crate_m: ShaderMaterial = _mat(Color(0.42, 0.31, 0.18), 0.8)
	var holes: Array[Rect2] = []
	for i: int in mini(window_count, WINDOW_Z.size()):
		holes.append(Rect2(WINDOW_Z[i] - WALL_Z0 - WINDOW_W * 0.5, WINDOW_BOTTOM, WINDOW_W, WINDOW_H))
	AtmoluxDemoProps.wall(_holder, Vector3(WALL_X, 0.0, WALL_Z0), Vector3(WALL_X, 0.0, WALL_Z1), WALL_H, holes, wall_m, 0.5)
	var day: Color = Color(1.0, 0.93, 0.78)
	for i: int in WINDOW_Z.size():
		var z: float = WINDOW_Z[i]
		if i < window_count:
			AtmoluxDemoProps.card(_holder, Vector3(WALL_X - 0.35, WINDOW_BOTTOM + WINDOW_H * 0.5, z),
				Vector3(0, 0, WINDOW_W + 0.6), Vector3(0, WINDOW_H + 0.6, 0), day)
		for k: int in 2:
			var zz: float = z - WINDOW_W * 0.5 + WINDOW_W * float(k + 1) / 3.0
			AtmoluxDemoProps.beam(_holder, Vector3(WALL_X + 0.02, WINDOW_BOTTOM, zz),
				Vector3(WALL_X + 0.02, WINDOW_BOTTOM + WINDOW_H, zz), 0.06, dark_wood)
		AtmoluxDemoProps.beam(_holder, Vector3(WALL_X + 0.02, WINDOW_BOTTOM + WINDOW_H * 0.5, z - WINDOW_W * 0.5),
			Vector3(WALL_X + 0.02, WINDOW_BOTTOM + WINDOW_H * 0.5, z + WINDOW_W * 0.5), 0.06, dark_wood)
		AtmoluxDemoProps.beam(_holder, Vector3(WALL_X - 0.05, WINDOW_BOTTOM - 0.03, z - WINDOW_W * 0.5 - 0.08),
			Vector3(WALL_X - 0.05, WINDOW_BOTTOM - 0.03, z + WINDOW_W * 0.5 + 0.08), 0.12, wood)
	# Props for scale, by the wall and at the back (the tub in the corner is what steams).
	AtmoluxDemoProps.barrel(_holder, Vector3(-3.9, 0, -3.7), 0.32, 0.9, wood, iron, 0.4)
	AtmoluxDemoProps.barrel(_holder, Vector3(-3.15, 0, -3.95), 0.30, 0.86, wood, iron, 2.1)
	AtmoluxDemoProps.crate(_holder, Vector3(0.5, 0, -3.7), 0.74, crate_m, dark_wood, 0.2)
	AtmoluxDemoProps.crate(_holder, Vector3(1.4, 0, -3.3), 0.62, crate_m, dark_wood, -0.3)


func _forest() -> void:
	var trunk: ShaderMaterial = _mat(Color(0.22, 0.16, 0.11), 0.9)
	var leaf: ShaderMaterial = _mat(Color(0.10, 0.17, 0.08), 1.0)
	var rock: ShaderMaterial = _mat(Color(0.24, 0.24, 0.22), 0.9)
	var spots: Array[Vector3] = [
		Vector3(-6.5, 0, -4.8), Vector3(-0.8, 0, -5.0), Vector3(3.2, 0, -4.9), Vector3(6.4, 0, -4.4),
		Vector3(-8.0, 0, -0.8), Vector3(7.6, 0, -0.6), Vector3(-7.0, 0, 3.4), Vector3(7.4, 0, 3.8),
	]
	for i: int in spots.size():
		AtmoluxDemoProps.tree(_holder, spots[i], 7.5 + float(i % 3) * 1.2, 11 + i * 17, trunk, leaf)
	AtmoluxDemoProps.tree(_holder, Vector3(-3.8, 0, -4.4), 11.0, 301, trunk, leaf)
	AtmoluxDemoProps.rock_cluster(_holder, Vector3(-4.6, 0, 1.2), 0.5, 4, 21, rock)
	AtmoluxDemoProps.rock_cluster(_holder, Vector3(4.2, 0, 0.6), 0.42, 3, 33, rock)


func _meadow() -> void:
	var trunk: ShaderMaterial = _mat(Color(0.3, 0.22, 0.14), 0.9)
	var leaf: ShaderMaterial = _mat(Color(0.22, 0.36, 0.12), 1.0)
	var rock: ShaderMaterial = _mat(Color(0.44, 0.42, 0.38), 0.9)
	AtmoluxDemoProps.tree(_holder, Vector3(-2.6, 0, -4.6), 9.5, 41, trunk, leaf)
	AtmoluxDemoProps.tree(_holder, Vector3(5.5, 0, -4.8), 6.0, 42, trunk, leaf)
	AtmoluxDemoProps.tree(_holder, Vector3(-7.0, 0, -4.2), 7.5, 43, trunk, leaf)
	AtmoluxDemoProps.rock_cluster(_holder, Vector3(-4.0, 0, 1.0), 0.45, 4, 51, rock)
	AtmoluxDemoProps.rock_cluster(_holder, Vector3(3.8, 0, 0.8), 0.4, 3, 52, rock)


func _cave() -> void:
	var rock: ShaderMaterial = _mat(Color(0.19, 0.20, 0.21), 0.9)
	var dark_rock: ShaderMaterial = _mat(Color(0.13, 0.14, 0.15), 0.9)
	var ring: Array[Vector3] = [
		Vector3(-6.5, 0, -3.5), Vector3(-3.0, 0, -4.6), Vector3(1.5, 0, -4.6), Vector3(5.0, 0, -4.0),
		Vector3(7.0, 0, -1.5), Vector3(7.0, 0, 2.0), Vector3(-7.5, 0, -0.5), Vector3(-7.0, 0, 3.0),
	]
	for i: int in ring.size():
		var h: float = 4.2 + float(i % 3) * 0.7
		AtmoluxDemoProps.rock(_holder, ring[i], Vector3(3.6 + float(i % 2) * 0.8, h, 3.2), float(i) * 0.7, 500 + i, dark_rock)
	# The roof: four slabs round the crack (a hole a little wider than the beam's opening).
	var y: float = 4.7
	var hw: float = 0.7
	var hd: float = 0.3
	var b: AtmoluxDemoProps.Builder = AtmoluxDemoProps.Builder.new()
	var cx: float = CAVE_CRACK.x
	var cz: float = CAVE_CRACK.z
	_roof_quad(b, -9.0, -9.0, 9.0, cz - hd, y)
	_roof_quad(b, -9.0, cz + hd, 9.0, 9.0, y)
	_roof_quad(b, -9.0, cz - hd, cx - hw, cz + hd, y)
	_roof_quad(b, cx + hw, cz - hd, 9.0, cz + hd, y)
	var roof: MeshInstance3D = MeshInstance3D.new()
	roof.mesh = b.mesh()
	roof.material_override = dark_rock
	_holder.add_child(roof)
	AtmoluxDemoProps.card(_holder, Vector3(cx, y + 0.5, cz), Vector3(hw * 2.4, 0, 0), Vector3(0, 0, hd * 2.4), Color(0.62, 0.74, 0.90))
	var spikes: Array[Vector3] = [Vector3(-4.6, 0, 1.4), Vector3(4.3, 0, 0.2), Vector3(3.6, 0, 2.8), Vector3(-4.0, 0, -3.2)]
	for i: int in spikes.size():
		AtmoluxDemoProps.rock(_holder, spikes[i], Vector3(0.55, 1.0 + float(i % 2) * 0.6, 0.55), float(i), 520 + i, rock)
	AtmoluxDemoProps.rock_cluster(_holder, Vector3(-3.2, 0, 2.6), 0.5, 4, 531, rock)
	AtmoluxDemoProps.rock_cluster(_holder, Vector3(3.0, 0, -2.4), 0.45, 3, 532, rock)
	AtmoluxDemoProps.rock_cluster(_holder, Vector3(1.8, 0, 3.4), 0.35, 3, 533, rock)


func _roof_quad(b: AtmoluxDemoProps.Builder, x0: float, z0: float, x1: float, z1: float, y: float) -> void:
	if x1 - x0 < 0.01 or z1 - z0 < 0.01:
		return
	b.quad(Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1), 2.0, 0.4)


func _underwater() -> void:
	var rock: ShaderMaterial = _mat(Color(0.16, 0.22, 0.22), 0.9)
	var kelp: ShaderMaterial = _mat(Color(0.10, 0.30, 0.20), 1.0)
	var wood: ShaderMaterial = _mat(Color(0.16, 0.18, 0.15), 0.8)
	var crate_m: ShaderMaterial = _mat(Color(0.18, 0.21, 0.17), 0.8)
	var iron: ShaderMaterial = _mat(Color(0.10, 0.12, 0.12), 0.6)
	var stalks: Array[Vector3] = [
		Vector3(-4.8, 0, -3.5), Vector3(-5.4, 0, -1.0), Vector3(-4.2, 0, 1.2), Vector3(4.6, 0, -4.0),
		Vector3(5.2, 0, -1.4), Vector3(4.4, 0, 1.8), Vector3(-2.6, 0, -4.8), Vector3(2.2, 0, -4.9),
	]
	for i: int in stalks.size():
		var at: Vector3 = stalks[i]
		var h: float = 2.6 + float(i % 3) * 0.9
		var lean: Vector3 = Vector3(cos(float(i) * 1.7) * 0.5, h, sin(float(i) * 1.7) * 0.5)
		AtmoluxDemoProps.beam(_holder, at, at + lean, 0.16, kelp)
		AtmoluxDemoProps.beam(_holder, at + lean * 0.55, at + lean * 0.55 + Vector3(cos(float(i) * 2.3) * 0.7, h * 0.35, sin(float(i) * 2.3) * 0.7), 0.1, kelp)
	AtmoluxDemoProps.rock_cluster(_holder, Vector3(-3.8, 0, 0.6), 0.6, 5, 601, rock)
	AtmoluxDemoProps.rock_cluster(_holder, Vector3(3.6, 0, 0.2), 0.5, 4, 602, rock)
	AtmoluxDemoProps.rock_cluster(_holder, Vector3(0.8, 0, -4.4), 0.7, 4, 603, rock)
	AtmoluxDemoProps.crate(_holder, Vector3(3.2, 0, 2.6), 0.7, crate_m, wood, 0.4)
	AtmoluxDemoProps.barrel(_holder, Vector3(-3.4, 0, 2.9), 0.3, 0.84, wood, iron, 0.9)
	AtmoluxDemoProps.card(_holder, Vector3(0.0, WATER_SURFACE_Y, 0.0), Vector3(80.0, 0.0, 0.0),
		Vector3(0.0, 0.0, 80.0), Color(0.28, 0.52, 0.62))


## Dark clumps of leaves high up behind the canopy beams' openings (slot 1).
func canopy_clumps() -> void:
	var leaf: ShaderMaterial = _mat(Color(0.05, 0.09, 0.04), 1.0)
	for i: int in 7:
		var a: float = 0.5 + float(i) * 0.9
		var p: Vector3 = Vector3(-5.5 + float(i) * 1.8, 6.4 + float(i % 2) * 0.7, -4.9)
		var m: MeshInstance3D = AtmoluxDemoProps.rock(_holder, p, Vector3(3.2, 2.0, 1.6), a, 700 + i, leaf, true)
		stage.adopt(m)


# ---------------------------------------------------------------- the camera

## The window openings (world), the first one the hero's. On the other sets: the canopy gaps the
## shafts come through.
func window_spots() -> Array[Vector3]:
	var out: Array[Vector3] = []
	match _theme:
		&"ATTIC":
			for z: float in WINDOW_Z:
				out.append(Vector3(WALL_X + 0.05, WINDOW_BOTTOM + WINDOW_H * 0.5, z))
		&"FOREST_DUSK", &"FOREST_NIGHT", &"FOREST_AUTUMN":
			out.append(Vector3(-2.3, 4.6, -2.4))
			out.append(Vector3(0.6, 4.8, -3.6))
			out.append(Vector3(-4.2, 4.2, 0.2))
		&"CAVE":
			out.append(CAVE_CRACK)
			out.append(Vector3(1.6, 4.3, -3.2))
			out.append(Vector3(-0.4, 4.4, 0.8))
		&"UNDERWATER":
			out.append(Vector3(-1.0, 5.2, -2.0))
			out.append(Vector3(1.4, 5.2, -3.2))
			out.append(Vector3(-2.8, 5.2, 0.4))
		_:
			out.append(Vector3(-1.2, 4.2, -1.8))
			out.append(Vector3(0.6, 4.4, -2.8))
			out.append(Vector3(-2.6, 4.0, -0.4))
	return out


## Puts the camera where a beam from `origin` to `hit` fills `share` of the frame height, at eye
## height, pitched CAM_PITCH_DEG down, straight in front of the beam's middle.
func frame_shaft(origin: Vector3, hit: Vector3, side: float = 0.0, share: float = 0.62) -> float:
	var mid: Vector3 = (origin + hit) * 0.5
	var span: float = maxf(absf(origin.y - hit.y), 1.0)
	var dist: float = span / (share * 2.0 * tan(deg_to_rad(CAM_FOV * 0.5)))
	var lift: float = atan((1.0 - 2.0 * CAM_CENTER_Y) * tan(deg_to_rad(CAM_FOV * 0.5)))
	var ray_pitch: float = deg_to_rad(CAM_PITCH_DEG) - lift
	var y: float = mid.y + dist * tan(ray_pitch)
	var eye: float = EYE_HEIGHT if absf(y - EYE_HEIGHT) < 0.6 else clampf(y, 1.2, 3.0)
	camera.position = Vector3(mid.x + side, eye, mid.z + dist)
	aim_camera_at(Vector3(mid.x, eye, mid.z))
	return dist


func frame_box(centre: Vector3, box: Vector3, share: float = 0.45, side: float = 0.0) -> float:
	var half: Vector3 = Vector3(0.0, box.y * 0.5, 0.0)
	return frame_shaft(centre + half, centre - half, side, share)


func aim_camera_at(point: Vector3) -> void:
	var d: Vector3 = point - camera.position
	var yaw: float = atan2(-d.x, -d.z)
	camera.rotation = Vector3(-deg_to_rad(CAM_PITCH_DEG), yaw, 0.0)


func place_azimuth(centre: Vector3, deg: float = THREE_AZIMUTH, dist: float = THREE_DIST) -> void:
	var a: float = deg_to_rad(deg)
	var pos: Vector3 = centre + Vector3(cos(a), 0.0, sin(a)) * dist
	pos.y = EYE_HEIGHT
	camera.position = pos
	aim_camera_at(centre)


func place_camera(pos: Vector3, look: Vector3) -> void:
	camera.position = pos
	camera.look_at(look, Vector3.UP)


## The sun and the ambient of the old stage's night were lifted per slot; the studio has one
## lighting, so a slot asks for a little more ambient light only.
func lift_ambient(energy: float) -> void:
	if stage.environment != null:
		stage.environment.ambient_light_energy = maxf(stage.environment.ambient_light_energy, energy)
