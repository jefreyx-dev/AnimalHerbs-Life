extends SceneTree

## Revisão rápida de animação com a cabeça 2D: salva 4 quadros por clipe.
##   godot --path . --script res://tests/preview_archer_anim.gd -- Walk Sword_Attack
## Os PNGs vão para %TEMP%/opencode/player_anim.

const PlayerVisualScript = preload("res://scripts/PlayerVisual.gd")
const OUT_DIR := "C:/Users/User/AppData/Local/Temp/opencode/player_anim"

var _camera: Camera3D
var _visual: Node3D


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(600, 700)
	var world := Node3D.new()
	root.add_child(world)
	_setup_environment(world)

	_visual = PlayerVisualScript.new()
	world.add_child(_visual)
	if not _visual.setup("male", 1.0, 1.0):
		printerr("Falha ao montar o visual")
		quit(1)
		return

	_camera = Camera3D.new()
	_camera.fov = 45.0
	_camera.near = 0.02
	world.add_child(_camera)
	_camera.current = true
	_camera.global_position = Vector3(1.9, 1.55, 2.6)
	_camera.look_at(Vector3(0.0, 0.78, 0.0), Vector3.UP)

	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	var clips := ["Walk", "Sword_Attack", "Charged_Spinning_Attack", "Idle_2hand"]
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		clips = args
	var anim: AnimationPlayer = _visual.animation_player()
	for clip in clips:
		if not anim.has_animation(clip):
			print("FALTA ", clip)
			continue
		anim.play(clip, 0.0, 1.0)
		anim.pause()
		var length: float = anim.get_animation(clip).length
		for i in 4:
			anim.seek(length * float(i) / 4.0, true)
			await process_frame
			await RenderingServer.frame_post_draw
			await process_frame
			var image := root.get_texture().get_image()
			image.save_png("%s/%s_%d.png" % [OUT_DIR, clip, i])
		print("CLIP ", clip)
	quit(0)


func _setup_environment(world: Node3D) -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.13, 0.14, 0.16)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.58, 0.55)
	env.ambient_light_energy = 1.1
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	world_env.environment = env
	world.add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.light_color = Color(1.0, 0.88, 0.72)
	sun.light_energy = 1.8
	sun.rotation_degrees = Vector3(-45.0, 35.0, 0.0)
	world.add_child(sun)

	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(8.0, 8.0)
	ground.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.32, 0.36, 0.20)
	ground.material_override = mat
	world.add_child(ground)
