extends SceneTree

## Mede o passo natural dos clipes de locomoção (sem root motion) para casar a
## velocidade da animação com a velocidade real do Player.
##
##   godot --headless --path . --script res://tests/calibrate_locomotion.gd

const PlayerVisualScript = preload("res://scripts/PlayerVisual.gd")
const SAMPLES := 48


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var visual := PlayerVisualScript.new()
	root.add_child(visual)
	if not visual.setup("male"):
		printerr("modelo não carregou")
		quit(1)
		return
	await process_frame

	var skeleton := visual.skeleton()
	var anim := visual.animation_player()
	if skeleton == null or anim == null:
		printerr("skeleton/animationplayer ausentes")
		quit(1)
		return

	var left := skeleton.find_bone("mixamorig_LeftFoot")
	var right := skeleton.find_bone("mixamorig_RightFoot")
	print("ossos: LeftFoot=%d RightFoot=%d" % [left, right])
	for name in ["Idle", "Walk", "Sprint", "Crouch_Idle", "Crouch_Fwd",
			"Sword_Attack", "Hit_Chest", "Interact", "Death01"]:
		if anim.has_animation(name):
			print("clipe %s: %.3fs" % [name, anim.get_animation(name).length])

	for name in ["Walk", "Sprint", "Crouch_Fwd"]:
		if not anim.has_animation(name):
			print("-- %s: ausente" % name)
			continue
		var clip := anim.get_animation(name)
		var duration := clip.length
		anim.play(name, 0.0)
		anim.seek(0.0, true)

		var lo_l := INF
		var hi_l := -INF
		var lo_r := INF
		var hi_r := -INF
		var unit := skeleton.global_transform.basis.get_scale().y
		for i in SAMPLES:
			var t := duration * float(i) / float(SAMPLES)
			anim.seek(t, true)
			var pl := skeleton.get_bone_global_pose(left).origin
			var pr := skeleton.get_bone_global_pose(right).origin
			lo_l = minf(lo_l, pl.y)
			hi_l = maxf(hi_l, pl.y)
			lo_r = minf(lo_r, pr.y)
			hi_r = maxf(hi_r, pr.y)
		var step_l := (hi_l - lo_l) * unit
		var step_r := (hi_r - lo_r) * unit
		var step := (step_l + step_r) * 0.5
		var natural := 2.0 * step / duration
		print("-- %s: duração %.3fs, passo L %.3f / R %.3f, velocidade natural %.2f m/s"
			% [name, duration, step_l, step_r, natural])

	anim.stop()
	quit(0)
