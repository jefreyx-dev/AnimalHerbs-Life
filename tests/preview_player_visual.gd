extends SceneTree

## Gera PNGs de revisão do arqueiro (corpo 3D + cabeça 2D).
## Roda com janela (não headless):
##   godot --path . --script res://tests/preview_player_visual.gd

const PlayerVisualScript = preload("res://scripts/PlayerVisual.gd")
const OUT_DIR := "res://docs/personagens"

# Câmera relativa ao jogador, no mesmo enquadramento do MainWorld:
# 2,05 m de altura + 4 m atrás no eixo Z, inclinação de -0,18 rad.
const CAM_HEIGHT := 2.05
const CAM_DISTANCE := 4.0
const CAM_PITCH := -0.18
const LOOK_HEIGHT := 1.55

var _world: Node3D
var _camera: Camera3D
var _visual: Node3D


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(720, 720)
	_world = Node3D.new()
	root.add_child(_world)
	_setup_environment()

	_visual = PlayerVisualScript.new()
	_world.add_child(_visual)
	if not _visual.setup("male", 1.0, 1.0):
		printerr("Falha ao montar o visual")
		quit(1)
		return

	_camera = Camera3D.new()
	_camera.fov = 55.0
	_camera.near = 0.05
	_world.add_child(_camera)
	_camera.current = true

	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(OUT_DIR))
	_visual.play("Idle")
	await _settle()
	await _shot("player_preview_front.png", 0.0)
	await _shot("player_preview_three_quarter.png", 45.0)
	await _shot("player_preview_side.png", 90.0)
	await _shot("player_preview_back.png", 180.0)
	await _closeup("player_head_closeup.png")
	print("OK: previews em " + OUT_DIR)
	quit(0)


func _setup_environment() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.18, 0.24, 0.34)
	sky_mat.sky_horizon_color = Color(0.68, 0.52, 0.36)
	sky_mat.ground_bottom_color = Color(0.12, 0.11, 0.10)
	sky.sky_material = sky_mat
	env.sky = sky
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.08
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_bloom = 0.18
	env.fog_enabled = true
	env.fog_light_color = Color(0.58, 0.48, 0.36)
	env.fog_density = 0.0015
	world_env.environment = env
	_world.add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.light_color = Color(1.0, 0.86, 0.68)
	sun.light_energy = 2.1
	sun.shadow_enabled = true
	sun.rotation_degrees = Vector3(-48.0, 38.0, 0.0)
	_world.add_child(sun)

	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(8.0, 8.0)
	ground.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.36, 0.45, 0.18)
	mat.roughness = 1.0
	ground.material_override = mat
	_world.add_child(ground)


func _cam_pose(yaw_degrees: float) -> void:
	var yaw := deg_to_rad(yaw_degrees)
	var basis := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, CAM_PITCH)
	_camera.global_position = Vector3(0.0, CAM_HEIGHT, 0.0) \
		+ basis * Vector3(0.0, 0.0, CAM_DISTANCE)
	var look := Vector3(0.0, LOOK_HEIGHT, 0.0) + basis * Vector3(0.0, 0.0, -10.0)
	_camera.look_at(look, Vector3.UP)


func _settle() -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	await process_frame


func _shot(file_name: String, yaw_degrees: float) -> void:
	_cam_pose(yaw_degrees)
	await _settle()
	await _save(file_name)


func _closeup(file_name: String) -> void:
	_camera.global_position = Vector3(0.45, 1.38, 1.15)
	_camera.look_at(Vector3(0.0, 1.26, 0.0), Vector3.UP)
	await _settle()
	await _save(file_name)


func _save(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var path := OUT_DIR + "/" + file_name
	var error := image.save_png(ProjectSettings.globalize_path(path))
	if error == OK:
		print("salvo ", path)
	else:
		printerr("falha ao salvar %s: %s" % [path, error_string(error)])
