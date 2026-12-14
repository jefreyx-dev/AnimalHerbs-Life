extends SceneTree

## Teste headless do visual do jogador: corpo arqueiro (rig Mixamo) + cabeça 2D.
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
	_check(ok, "carrega o corpo do arqueiro")
	_check(visual.expression() == PlayerVisualScript.EXPR_NEUTRAL,
		"começa com expressão neutra")
	await process_frame

	var skeleton := visual.skeleton()
	_check(skeleton != null, "tem Skeleton3D")
	if skeleton != null:
		_check(skeleton.get_bone_count() == 65,
			"tem 65 ossos (achei %d)" % skeleton.get_bone_count())
		_check(skeleton.find_bone("mixamorig_Head") >= 0,
			"tem o osso mixamorig_Head")
		_check(skeleton.find_bone("mixamorig_RightHand") >= 0,
			"tem o osso mixamorig_RightHand")

	var anim := visual.animation_player()
	_check(anim != null, "tem AnimationPlayer")
	if anim != null:
		for name in ["Idle", "Walk", "Sprint", "Crouch_Idle", "Crouch_Fwd",
				"Sword_Attack", "Hit_Chest", "Interact", "Death01"]:
			_check(anim.has_animation(name), "tem o clipe %s" % name)
		_check(not anim.has_animation("A_TPose"), "não expõe o clipe de referência A_TPose")

	_check(visual.height() > 1.65 and visual.height() < 1.90,
		"altura total em metros (%.2f)" % visual.height())
	_check(visual.weapon_pivot() != null, "tem ponto de encaixe da arma")
	_check(visual.weapon_pivot() != null and visual.weapon_pivot().get_node_or_null("Bow") != null,
		"arco modelado preso ao punho direito")
	_check(visual.find_child("Quiver", true, false) != null,
		"aljava com flechas nas costas")
	var attack_time := visual.attack_duration(2.2)
	_check(attack_time > 0.55 and attack_time < 0.85,
		"duração do ataque a 2,2x (%.2fs)" % attack_time)
	_check(visual.attack_duration(3.0) < attack_time,
		"ataque mais rápido encurta a duração")
	_check(visual.death_duration() > 1.8,
		"duração da morte (%.2fs)" % visual.death_duration())

	var walk_natural := visual.natural_speed("Walk")
	_check(walk_natural > 0.6 and walk_natural < 2.0,
		"passo natural do Walk medido (%.2f m/s)" % walk_natural)
	visual.play_move(false, false, true, 6.2)
	_check(anim != null and anim.get_playing_speed() > 1.5,
		"Walk acelera junto com o movimento (%.2fx)" % anim.get_playing_speed())
	visual.play_move(true, false, true, 9.6)
	_check(anim != null and anim.current_animation == "Sprint",
		"toca Sprint ao correr")

	var body_material := _body_material(visual)
	_check(body_material is ShaderMaterial and body_material.shader
		== PlayerVisualScript.TOON_SHADER,
		"corpo usa o shader de cel shading")
	_check(body_material != null and body_material.next_pass != null,
		"corpo tem contorno por next_pass")
	var albedo := _shader_texture(visual, "albedo_tex")
	_check(albedo != null and albedo.resource_path.contains("archer_texture"),
		"mantém a textura PBR do arqueiro (%s)" % (albedo.resource_path if albedo else "nenhuma"))

	var head := visual.find_child("HeadBillboard", true, false) as Sprite3D
	_check(head != null, "cria a cabeça 2D")
	if head != null:
		_check(head.hframes == 4, "cabeça tem 4 vistas (achei %d)" % head.hframes)
		_check(head.vframes == 5, "cabeça tem 5 expressões (achei %d)" % head.vframes)
		_check(head.material_override is ShaderMaterial, "cabeça usa shader próprio")
	visual.play_attack(2.2)
	_check(visual.expression() == PlayerVisualScript.EXPR_ATTACK and head != null
		and head.frame == PlayerVisualScript.EXPR_ATTACK * 4 + visual.head_view(),
		"ataque usa a expressão de ataque")
	visual.play_move(true, false, true, 9.6)
	_check(visual.expression() == PlayerVisualScript.EXPR_RUN and head != null
		and head.frame == PlayerVisualScript.EXPR_RUN * 4 + visual.head_view(),
		"corrida usa a expressão de esforço")
	visual.play_move(false, false, true, 6.2)
	_check(visual.expression() == PlayerVisualScript.EXPR_NEUTRAL,
		"andar volta à expressão neutra")
	visual.play_hit()
	_check(visual.expression() == PlayerVisualScript.EXPR_HURT,
		"dano usa a expressão de dor")
	visual.play_death()
	_check(visual.expression() == PlayerVisualScript.EXPR_DEAD,
		"morte usa a expressão de olhos fechados")
	var head_mat := head.material_override as ShaderMaterial if head else null
	_check(head_mat != null and head_mat.get_shader_parameter("hair_mask") != null,
		"cabeça tem máscara de cabelo")
	_check(head_mat != null and is_equal_approx(
		float(head_mat.get_shader_parameter("hair_tint_strength")), 0.0),
		"cabelo Natural mantém a pintura original")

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

	# Mira: pose procedural no esqueleto, arco vertical e aljava pequena.
	_check(visual.skeleton().get_node_or_null("AimPose") != null,
		"esqueleto tem modificador de mira")
	_check(visual.bow_node() != null, "expõe o nó do arco")
	var quiver := visual.find_child("Quiver", true, false) as Node3D
	_check(quiver != null and quiver.get_node_or_null("Tube") != null,
		"aljava tem tubo")
	visual.play_idle()
	visual.set_aiming(true)
	await create_timer(0.45).timeout
	_check(visual.aim_weight() > 0.8, "peso da pose de mira sobe (%.2f)" % visual.aim_weight())
	if visual.bow_node() != null:
		var bow_axis := visual.bow_node().global_transform.basis.y.normalized()
		_check(absf(bow_axis.dot(Vector3.UP)) > 0.9,
			"arco fica vertical durante a mira (%.2f)" % bow_axis.dot(Vector3.UP))
	visual.set_aiming(false)
	await create_timer(0.3).timeout
	_check(visual.aim_weight() < 0.2, "peso da pose de mira desce ao soltar")

	# O twist dos braços é aplicado uma vez por setup: a prévia da criação e o
	# apply_appearance chamam setup duas vezes e não podem acumular o giro.
	var twist_before = _arm_key(visual.animation_player(), "mixamorig_LeftArm")
	_check(visual.setup("male"), "segundo setup recarrega o modelo")
	var twist_after = _arm_key(visual.animation_player(), "mixamorig_LeftArm")
	_check(twist_before != null and twist_after != null
		and (twist_before as Quaternion).angle_to(twist_after as Quaternion) < 0.001,
		"setup repetido não acumula o twist dos braços")

	# Leitura dos braços: o modificador inclina um pouco o braço para frente e
	# abre para fora. O ângulo frontal é pequeno de propósito (a aba da ombreira
	# não pode descolar); a abdução é que tira o braço de trás da capa.
	var arm_mod := visual.skeleton().get_node_or_null("ArmPose")
	_check(arm_mod != null, "esqueleto tem modificador de leitura dos braços")
	if arm_mod != null:
		visual.play_idle()
		await process_frame
		var sk := visual.skeleton()
		var hand_i := sk.find_bone("mixamorig_RightHand")
		var before := (sk.global_transform * sk.get_bone_global_pose(hand_i).origin)
		arm_mod.call("_process_modification")
		var after := (sk.global_transform * sk.get_bone_global_pose(hand_i).origin)
		_check(after.z > before.z + 0.015,
			"braço direito vem para a frente da capa (%.3f -> %.3f)" % [before.z, after.z])
		_check(after.x < before.x - 0.005,
			"braço direito abre para fora da capa (%.3f -> %.3f)" % [before.x, after.x])

	var tinted := PlayerVisualScript.new()
	root.add_child(tinted)
	var red_hair := Color(0.62, 0.24, 0.12)
	_check(tinted.setup("male", 0.9, 1.05, red_hair),
		"recarrega com altura/porte e cabelo tingido")
	var tinted_head := tinted.find_child("HeadBillboard", true, false) as Sprite3D
	var tinted_mat := tinted_head.material_override as ShaderMaterial if tinted_head else null
	_check(tinted_mat != null and (tinted_mat.get_shader_parameter("hair_tint") as Color)
		.is_equal_approx(red_hair), "cabelo escolhido chega ao shader")
	_check(tinted.height() < visual.height(), "altura escolhida encolhe o personagem (%.2f)" % tinted.height())

	# A vista da cabeça troca com o ângulo da câmera em relação ao personagem.
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.global_position = visual.global_position + Vector3(0.0, 1.2, 4.0)
	camera.current = true
	await process_frame
	_check(visual.head_view() == PlayerVisualScript.VIEW_FRONT,
		"câmera na frente mostra a vista frontal (%d)" % visual.head_view())
	camera.global_position = visual.global_position + Vector3(0.0, 1.2, -4.0)
	await process_frame
	_check(visual.head_view() == PlayerVisualScript.VIEW_BACK,
		"câmera atrás mostra a vista de costas (%d)" % visual.head_view())
	camera.global_position = visual.global_position + Vector3(4.0, 1.2, 0.0)
	await process_frame
	_check(visual.head_view() == PlayerVisualScript.VIEW_SIDE,
		"câmera ao lado mostra o perfil (%d)" % visual.head_view())
	if head != null:
		var facing := head.global_transform.basis.z
		_check(facing.dot(Vector3.RIGHT) > 0.9,
			"cabeça gira para encarar a câmera (%.2f)" % facing.dot(Vector3.RIGHT))

	print("RESULTADO: %d falha(s)" % failures)
	quit(0 if failures == 0 else 1)


func _check(condition: bool, label: String) -> void:
	if condition:
		print("OK: " + label)
	else:
		failures += 1
		printerr("FALHA: " + label)


func _arm_key(anim: AnimationPlayer, bone: String):
	if anim == null:
		return null
	var clip := anim.get_animation("Idle")
	if clip == null:
		return null
	for i in clip.get_track_count():
		if clip.track_get_type(i) != Animation.TYPE_ROTATION_3D:
			continue
		if str(clip.track_get_path(i)).ends_with(":" + bone):
			return clip.track_get_key_value(i, 0)
	return null


func _shader_texture(node: Node, parameter: String) -> Texture2D:
	if node is MeshInstance3D:
		var mesh := node as MeshInstance3D
		if mesh.mesh != null:
			for surface in mesh.mesh.get_surface_count():
				var material := mesh.get_active_material(surface)
				if material is ShaderMaterial:
					var texture := (material as ShaderMaterial).get_shader_parameter(
						parameter) as Texture2D
					if texture != null:
						return texture
	for child in node.get_children():
		var found := _shader_texture(child, parameter)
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
					if texture != null and texture.resource_path.contains("archer_texture"):
						return material
	for child in node.get_children():
		var found := _body_material(child)
		if found != null:
			return found
	return null
