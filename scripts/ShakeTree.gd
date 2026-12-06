extends StaticBody3D
class_name ShakeTree

## Placeholder primitive tree that shakes, squashes/deforms, and spawns particles on hit.

var visual_root: Node3D
var debug_hitbox: MeshInstance3D
var hit_particles: GPUParticles3D
var _shake_strength: float = 0.0

func _ready() -> void:
	_build_tree()
	GameState.debug_hitbox_toggled.connect(func(v: bool): debug_hitbox.visible = v)
	debug_hitbox.visible = GameState.debug_hitboxes_visible

func _build_tree() -> void:
	var col := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 0.65
	cyl.height = 3.2
	col.shape = cyl
	col.position = Vector3(0, 1.6, 0)
	add_child(col)

	visual_root = Node3D.new()
	add_child(visual_root)

	var mat_trunk := StandardMaterial3D.new()
	mat_trunk.albedo_color = Color(0.36, 0.23, 0.14)
	mat_trunk.roughness = 0.85

	var mat_leaf := StandardMaterial3D.new()
	mat_leaf.albedo_color = Color(0.20, 0.48, 0.22)
	mat_leaf.roughness = 0.65

	var trunk := MeshInstance3D.new()
	var tmesh := CylinderMesh.new()
	tmesh.top_radius = 0.34
	tmesh.bottom_radius = 0.52
	tmesh.height = 2.4
	trunk.mesh = tmesh
	trunk.material_override = mat_trunk
	trunk.position = Vector3(0, 1.2, 0)
	visual_root.add_child(trunk)

	for i in range(3):
		var canopy := MeshInstance3D.new()
		var smesh := SphereMesh.new()
		smesh.radius = 1.25 - i * 0.22
		smesh.height = 1.75 - i * 0.25
		canopy.mesh = smesh
		canopy.material_override = mat_leaf
		canopy.position = Vector3((i - 1) * 0.4, 2.7 + i * 0.55, (i % 2) * 0.3)
		visual_root.add_child(canopy)

	# Debug hitbox
	var dmat := StandardMaterial3D.new()
	dmat.albedo_color = Color(0.95, 0.75, 0.15, 0.25)
	dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	debug_hitbox = MeshInstance3D.new()
	var dmesh := CylinderMesh.new()
	dmesh.top_radius = 0.72
	dmesh.bottom_radius = 0.72
	dmesh.height = 3.3
	debug_hitbox.mesh = dmesh
	debug_hitbox.material_override = dmat
	debug_hitbox.position = Vector3(0, 1.65, 0)
	add_child(debug_hitbox)

	# Leaf burst particles
	hit_particles = GPUParticles3D.new()
	hit_particles.emitting = false
	hit_particles.one_shot = true
	hit_particles.amount = 14
	hit_particles.lifetime = 0.65
	hit_particles.explosiveness = 0.9
	hit_particles.position = Vector3(0, 2.3, 0)
	var pmat := ParticleProcessMaterial.new()
	pmat.direction = Vector3(0, 1, 0)
	pmat.spread = 80.0
	pmat.initial_velocity_min = 2.0
	pmat.initial_velocity_max = 5.0
	pmat.gravity = Vector3(0, -9.8, 0)
	hit_particles.process_material = pmat
	var pmesh := BoxMesh.new()
	pmesh.size = Vector3(0.16, 0.08, 0.16)
	hit_particles.draw_pass_1 = pmesh
	add_child(hit_particles)

func _process(delta: float) -> void:
	if _shake_strength > 0.005:
		_shake_strength = lerpf(_shake_strength, 0.0, delta * 9.0)
		visual_root.rotation.z = sin(Time.get_ticks_msec() * 0.055) * _shake_strength
		visual_root.rotation.x = cos(Time.get_ticks_msec() * 0.048) * _shake_strength * 0.7
		visual_root.scale = visual_root.scale.lerp(Vector3.ONE, delta * 12.0)
	else:
		visual_root.rotation = Vector3.ZERO
		visual_root.scale = visual_root.scale.lerp(Vector3.ONE, delta * 12.0)

func take_hit(_damage: float, _from_pos: Vector3, _is_stealth: bool) -> void:
	_shake_strength = 0.22
	visual_root.scale = Vector3(1.22, 0.78, 1.22)
	hit_particles.restart()
	hit_particles.emitting = true
	if randf() < 0.45:
		GameState.add_item("seed_jaca", "Semente de Jaca-Pau", "seed", 1, {"plant_id": "jaca_pau", "rank": "B"})
