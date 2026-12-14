extends SceneTree

## Teste headless da mira e do disparo de flechas.
##   godot --headless --path . --script res://tests/test_archery.gd

const PlayerVisualScript = preload("res://scripts/PlayerVisual.gd")

var failures := 0
var hits := 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	change_scene_to_file("res://scenes/Main.tscn")
	for i in 3:
		await process_frame
	var main := current_scene
	_check(main != null, "Main.tscn carrega")
	if main == null:
		_finish()
		return
	var creation = main.get("character_creation")
	if creation != null:
		creation.confirm()
		await process_frame
		await process_frame
	var player = main.get("player")
	_check(player != null, "Player existe")
	if player == null:
		_finish()
		return
	var archery = player.get("archery")
	_check(archery != null, "Player cria o ArcheryController")
	if archery == null:
		_finish()
		return
	var visual = player.get("player_visual")
	_check(visual != null, "Player tem PlayerVisual")
	if visual == null:
		_finish()
		return

	var skeleton := visual.skeleton() as Skeleton3D
	_check(skeleton.get_node_or_null("AimPose") != null,
		"esqueleto tem o modificador de mira")
	_check(visual.weapon_pivot() != null and visual.weapon_pivot().get_node_or_null("Bow") != null,
		"arco preso ao punho")

	# Pose de mira: chama o modificador (no headless o callback do
	# SkeletonModifier3D não roda sem a janela).
	visual.play_idle()
	visual.set_aiming(true)
	for i in 20:
		await process_frame
	var modifier = skeleton.get_node_or_null("AimPose")
	modifier.set("influence", 1.0)
	modifier.call("_process_modification")
	var arm_index := skeleton.find_bone("mixamorig_RightArm")
	var arm_dir := (skeleton.global_transform.basis
		* skeleton.get_bone_global_pose(arm_index).basis.y).normalized()
	_check(arm_dir.z > 0.75, "mira estende o braço do arco para frente (%.2f)" % arm_dir.z)
	var hand_index := skeleton.find_bone("mixamorig_LeftHand")
	var hand_world := skeleton.global_transform * skeleton.get_bone_global_pose(hand_index).origin
	_check(hand_world.y > 1.3, "mão da corda sobe até o rosto (y=%.2f)" % hand_world.y)

	# O arco precisa ficar na mão do arco (a pose de mira roda depois do _process).
	var aim_hand: Vector3 = modifier.get("aim_hand_world")
	visual.set("_aim_weight", 1.0)
	visual.call("_update_bow_aim")
	var bow_pos: Vector3 = visual.bow_node().global_position
	_check(bow_pos.distance_to(aim_hand) < 0.25,
		"arco acompanha a mão na mira (%.2f m)" % bow_pos.distance_to(aim_hand))

	# Disparo contra um alvo falso com colisão.
	var target := _make_target(Vector3(0.0, 0.0, 7.0))
	main.add_child(target)
	archery.set("locked_target", target)
	var arrow = archery.call("fire")
	_check(arrow != null, "fire() cria uma flecha")
	var gs := root.get_node_or_null("GameState")
	_check(gs != null and float(gs.get("player_stamina")) < float(gs.get("player_max_stamina")),
		"disparo consome stamina")
	if arrow != null:
		for i in 90:
			await physics_frame
			if is_instance_valid(target):
				hits = int(target.get("hits"))
			if not is_instance_valid(arrow) or hits > 0:
				break
	_check(hits == 1, "a flecha acerta o alvo e chama take_hit (hits=%d)" % hits)
	if arrow != null and is_instance_valid(arrow):
		arrow.queue_free()
	target.queue_free()
	_finish()


func _make_target(pos: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = "AimTarget"
	body.position = pos
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.45
	capsule.height = 1.4
	shape.shape = capsule
	shape.position = Vector3(0.0, 0.7, 0.0)
	body.add_child(shape)
	var script := GDScript.new()
	script.source_code = "extends StaticBody3D\nvar hits := 0\nfunc take_hit(_d, _p, _s):\n\thits += 1\n"
	script.reload()
	body.set_script(script)
	body.set("hits", 0)
	hits = 0
	return body


func _finish() -> void:
	print("RESULTADO: %d falha(s)" % failures)
	quit(0 if failures == 0 else 1)


func _check(condition: bool, label: String) -> void:
	if condition:
		print("OK: " + label)
	else:
		failures += 1
		printerr("FALHA: " + label)
