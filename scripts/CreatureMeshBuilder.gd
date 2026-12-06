extends Node
class_name CreatureMeshBuilder

## Builds modular primitive-based 3D rigs for HerbBeasts using merged plant + animal DNA genes.

static func build_herbbeast_rig(hb: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "HerbBeastRig"
	var genes: Dictionary = hb.get("genes", {})
	var primary: Color = genes.get("primary_color", Color(0.3, 0.7, 0.3))
	var secondary: Color = genes.get("secondary_color", Color(0.6, 0.4, 0.2))
	var scale_mod: float = genes.get("scale_mod", 1.0)
	var body_shape: String = genes.get("body_shape", "trunk")
	var head_shape: String = genes.get("head_shape", "spiky")
	var limb_style: String = genes.get("limb_style", "roots")

	var mat_primary := StandardMaterial3D.new()
	mat_primary.albedo_color = primary
	mat_primary.roughness = 0.55

	var mat_secondary := StandardMaterial3D.new()
	mat_secondary.albedo_color = secondary
	mat_secondary.roughness = 0.45

	# Body primitive
	var body := MeshInstance3D.new()
	if body_shape == "serpent":
		var cap := CapsuleMesh.new()
		cap.radius = 0.26
		cap.height = 1.15
		body.mesh = cap
		body.rotation_degrees.x = 70.0
		body.position = Vector3(0, 0.42, 0)
	elif body_shape == "bulb":
		var sph := SphereMesh.new()
		sph.radius = 0.42
		sph.height = 0.78
		body.mesh = sph
		body.position = Vector3(0, 0.45, 0)
	else:
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.28
		cyl.bottom_radius = 0.38
		cyl.height = 0.85
		body.mesh = cyl
		body.position = Vector3(0, 0.45, 0)
	body.material_override = mat_primary
	root.add_child(body)

	# Head primitive
	var head := MeshInstance3D.new()
	if head_shape == "fanged":
		var box := BoxMesh.new()
		box.size = Vector3(0.46, 0.38, 0.52)
		head.mesh = box
	elif head_shape == "spiky":
		var prism := PrismMesh.new()
		prism.size = Vector3(0.48, 0.52, 0.48)
		head.mesh = prism
	else:
		var sph := SphereMesh.new()
		sph.radius = 0.3
		head.mesh = sph
	head.material_override = mat_secondary
	head.position = Vector3(0, 0.92, 0.15)
	root.add_child(head)

	if head_shape == "fanged" or hb.get("fusion_count", 0) > 0:
		var doc := GLTFDocument.new()
		var state := GLTFState.new()
		if doc.append_from_file(ProjectSettings.globalize_path("res://assets/models/beast_horns.glb"), state) == OK:
			var horns := doc.generate_scene(state) as Node3D
			if horns:
				horns.position = Vector3(0, 1.12, 0.15)
				root.add_child(horns)

	# Limbs / Claws / Roots
	for side in [-1.0, 1.0]:
		var limb := MeshInstance3D.new()
		var lmesh := BoxMesh.new()
		lmesh.size = Vector3(0.14, 0.42, 0.18) if limb_style == "claws" else Vector3(0.12, 0.35, 0.24)
		limb.mesh = lmesh
		limb.material_override = mat_secondary
		limb.position = Vector3(side * 0.38, 0.26, 0.08)
		limb.rotation_degrees.z = side * -18.0
		root.add_child(limb)

	root.scale = Vector3.ONE * scale_mod
	return root
