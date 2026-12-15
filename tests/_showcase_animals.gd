extends Node3D

const VISUALS := [
	["cao_raivoso", preload("res://scripts/CaoRaivosoVisual.gd")],
	["rato", preload("res://scripts/RatoVisual.gd")],
	["galo", preload("res://scripts/GaloVisual.gd")],
	["avestruz", preload("res://scripts/AvestruzVisual.gd")],
	["cervo", preload("res://scripts/CervoVisual.gd")],
	["elefante", preload("res://scripts/ElefanteVisual.gd")],
	["iena", preload("res://scripts/IenaVisual.gd")],
	["javali", preload("res://scripts/JavaliVisual.gd")],
	["minhocucu", preload("res://scripts/MinhocucuVisual.gd")],
]

func _ready() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.12, 0.14, 0.12)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.66, 0.62)
	env.ambient_light_energy = 1.1
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -38, 0)
	sun.light_energy = 1.2
	add_child(sun)

	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(46, 46)
	ground.mesh = plane
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.24, 0.34, 0.18)
	gmat.roughness = 0.95
	ground.material_override = gmat
	add_child(ground)

	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 9.5
	cam.position = Vector3(0, 6.0, 18.0)
	cam.look_at_from_position(cam.position, Vector3(0, 1.5, 0), Vector3.UP)
	add_child(cam)
	cam.make_current()
	await get_tree().process_frame

	for i in VISUALS.size():
		var entry: Array = VISUALS[i]
		var visual := (entry[1] as GDScript).new() as RiggedAnimalVisual
		add_child(visual)
		visual.setup()
		visual.position = Vector3((i - 4) * 2.5, 0.0, 0.0)
		visual.rotation.y = 0.0
		var label := Label3D.new()
		label.text = str(entry[0])
		label.position = visual.position + Vector3(0, 3.5, 0)
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.font_size = 40
		label.outline_size = 10
		label.no_depth_test = true
		add_child(label)

	await get_tree().create_timer(1.5).timeout
	var img := get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://prints"))
	var out_path := ProjectSettings.globalize_path("user://prints/showcase_animals.png")
	print("SHOWCASE_SAVE ", img.save_png(out_path), " ", out_path)
	get_tree().quit()
