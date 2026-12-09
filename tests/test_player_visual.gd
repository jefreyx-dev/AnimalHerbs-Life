extends SceneTree

## Teste headless do visual do jogador: modelo Quaternius + UAL.
##
## Roda com:
##   godot --headless --path . --script res://tests/test_player_visual.gd

const PlayerVisualScript = preload("res://scripts/PlayerVisual.gd")

var failures := 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var visual := PlayerVisualScript.new()
	root.add_child(visual)
	var ok := visual.setup("male")
	_check(ok, "carrega o modelo masculino")
	await process_frame

	var skeleton := visual.skeleton()
	_check(skeleton != null, "tem Skeleton3D")
	if skeleton != null:
		_check(skeleton.get_bone_count() == 65,
			"tem 65 ossos (achei %d)" % skeleton.get_bone_count())
		_check(skeleton.find_bone("hand_r") >= 0, "tem o osso hand_r")

	var anim := visual.animation_player()
	_check(anim != null, "tem AnimationPlayer")
	if anim != null:
		for name in ["Idle", "Walk", "Sprint", "Crouch_Idle", "Crouch_Fwd",
				"Sword_Attack", "Hit_Chest", "Interact", "Death01"]:
			_check(anim.has_animation(name), "tem o clipe %s" % name)

	_check(visual.height() > 1.6 and visual.height() < 2.0,
		"altura em metros (%.2f)" % visual.height())
	_check(visual.weapon_pivot() != null, "tem ponto de encaixe da arma")
	var attack_time := visual.attack_duration(2.2)
	_check(attack_time > 0.55 and attack_time < 0.85,
		"duração do ataque a 2,2x (%.2fs)" % attack_time)
	_check(visual.attack_duration(3.0) < attack_time,
		"ataque mais rápido encurta a duração")
	var walk_natural := visual.natural_speed("Walk")
	_check(walk_natural > 0.8 and walk_natural < 1.3,
		"passo natural do Walk medido (%.2f m/s)" % walk_natural)
	visual.play_move(false, false, true, 6.2)
	_check(anim != null and anim.get_playing_speed() > 1.5,
		"Walk acelera junto com o movimento (%.2fx)" % anim.get_playing_speed())
	visual.play_move(true, false, true, 9.6)
	_check(anim != null and anim.current_animation == "Sprint",
		"toca Sprint ao correr")
	var albedo := _body_albedo(visual)
	_check(albedo != null and albedo.resource_path.to_lower().contains("survivor"),
		"aplica a textura de sobrevivente (%s)" % (albedo.resource_path if albedo else "nenhuma"))

	var body_material := _body_material(visual)
	_check(body_material is ShaderMaterial and body_material.shader
		== PlayerVisualScript.TOON_SHADER,
		"corpo usa o shader de cel shading")
	_check(body_material != null and body_material.next_pass != null,
		"corpo tem contorno por next_pass")

	var hair := visual.find_child("HairCap", true, false) as MeshInstance3D
	_check(hair != null, "cria a calota de cabelo provisória")
	if hair != null:
		var hair_mat := hair.material_override as ShaderMaterial
		var natural: Color = hair_mat.get_shader_parameter("flat_color") if hair_mat else Color.BLACK
		_check(hair_mat != null and natural.is_equal_approx(
			PlayerVisualScript.DEFAULT_HAIR_COLOR),
			"cabelo Natural usa o tom padrão")
	_check(visual.find_child("HairBack", true, false) != null,
		"cria o volume de cabelo da nuca")

	if anim != null and anim.has_animation("Walk"):
		var walk := anim.get_animation("Walk")
		var has_motion_track := false
		for i in walk.get_track_count():
			var type := walk.track_get_type(i)
			if type == Animation.TYPE_POSITION_3D or type == Animation.TYPE_SCALE_3D:
				has_motion_track = true
		_check(not has_motion_track, "Walk sem trilhas de posição/escala (sem root motion)")
		visual.play_move(false, false, true)
		_check(anim.current_animation == "Walk", "toca Walk ao andar")
		_check(anim.is_playing(), "AnimationPlayer está tocando")

	var female := PlayerVisualScript.new()
	root.add_child(female)
	var red_hair := Color(0.62, 0.24, 0.12)
	_check(female.setup("female", 0.9, 1.05, red_hair),
		"carrega o modelo feminino com altura/escala e cabelo")
	var female_hair := female.find_child("HairCap", true, false) as MeshInstance3D
	var female_hair_mat: ShaderMaterial = null
	if female_hair != null:
		female_hair_mat = female_hair.material_override as ShaderMaterial
	var female_hair_color: Color = female_hair_mat.get_shader_parameter("flat_color") \
		if female_hair_mat else Color.BLACK
	_check(female_hair_mat != null and female_hair_color.is_equal_approx(red_hair),
		"cabelo escolhido tinge a calota")
	var female_skeleton := female.skeleton()
	_check(female_skeleton != null and female_skeleton.get_bone_count() == 65,
		"modelo feminino mantém os 65 ossos")
	_check(female.height() > 1.4 and female.height() < 1.9,
		"altura do feminino escala (%.2f)" % female.height())
	var female_albedo := _body_albedo(female)
	_check(female_albedo != null and female_albedo.resource_path.to_lower().contains("female_survivor"),
		"feminino usa a textura própria")

	print("RESULTADO: %d falha(s)" % failures)
	quit(0 if failures == 0 else 1)


func _check(condition: bool, label: String) -> void:
	if condition:
		print("OK: " + label)
	else:
		failures += 1
		printerr("FALHA: " + label)


func _body_albedo(node: Node) -> Texture2D:
	if node is MeshInstance3D:
		var mesh := node as MeshInstance3D
		if mesh.mesh != null:
			for surface in mesh.mesh.get_surface_count():
				var material := mesh.get_active_material(surface)
				var texture: Texture2D = null
				if material is ShaderMaterial:
					texture = (material as ShaderMaterial).get_shader_parameter(
						"albedo_tex") as Texture2D
				elif material is BaseMaterial3D:
					texture = (material as BaseMaterial3D).albedo_texture
				if texture != null and texture.resource_path.to_lower().contains("superhero"):
					return texture
	for child in node.get_children():
		var found := _body_albedo(child)
		if found != null:
			return found
	return null


func _body_material(node: Node) -> Material:
	if node is MeshInstance3D:
		var mesh := node as MeshInstance3D
		if mesh.mesh != null:
			for surface in mesh.mesh.get_surface_count():
				var material := mesh.get_active_material(surface)
				if material is ShaderMaterial:
					var texture := (material as ShaderMaterial).get_shader_parameter(
						"albedo_tex") as Texture2D
					if texture != null and texture.resource_path.to_lower().contains("superhero"):
						return material
	for child in node.get_children():
		var found := _body_material(child)
		if found != null:
			return found
	return null
