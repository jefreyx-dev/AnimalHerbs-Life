extends Node3D

const ANIMALS := {
	"cao_raivoso": preload("res://scripts/CaoRaivosoVisual.gd"),
	"rato": preload("res://scripts/RatoVisual.gd"),
	"galo": preload("res://scripts/GaloVisual.gd"),
	"avestruz": preload("res://scripts/AvestruzVisual.gd"),
	"cervo": preload("res://scripts/CervoVisual.gd"),
	"elefante": preload("res://scripts/ElefanteVisual.gd"),
	"iena": preload("res://scripts/IenaVisual.gd"),
	"javali": preload("res://scripts/JavaliVisual.gd"),
	"minhocucu": preload("res://scripts/MinhocucuVisual.gd"),
}

func _ready() -> void:
	for id in ANIMALS:
		await _inspect(id, ANIMALS[id])
		print("---")
	await _spawn_mobs()
	get_tree().quit()

func _inspect(id: String, script: GDScript) -> void:
	var visual := script.new() as RiggedAnimalVisual
	add_child(visual)
	var ok := visual.setup()
	if not ok:
		print("VISUAL ", id, " SETUP FAIL")
		return
	await get_tree().process_frame
	var anim := visual._anim as AnimationPlayer
	var skel: Skeleton3D = null
	for node in _collect(visual._model):
		if node is Skeleton3D:
			skel = node
			break
	if anim == null or skel == null:
		print("VISUAL ", id, " anim=", anim, " skel=", skel)
		return
	var model_scale := visual._model.scale.x
	print("VISUAL ", id, " clips=", anim.get_animation_list(), " bones=", skel.get_bone_count(),
		" scale=", snappedf(model_scale, 0.001))
	var foot_names := ["BackLowerLeg.L", "BackLowerLeg.R"]
	if id == "minhocucu":
		foot_names = ["Head"]
	for clip in ["Walk", "Run"]:
		if not anim.has_animation(clip):
			continue
		var a := anim.get_animation(clip)
		anim.play(clip, 0.0)
		var lo := 1e9
		var hi := -1e9
		var heads_lo := 1e9
		var heads_hi := -1e9
		var head_idx := skel.find_bone("Head")
		for i in 30:
			anim.seek(a.length * float(i) / 30.0, true)
			await get_tree().process_frame
			for fname in foot_names:
				var idx := skel.find_bone(fname)
				if idx >= 0:
					var z := skel.get_bone_global_pose(idx).origin.z
					lo = minf(lo, z)
					hi = maxf(hi, z)
			if head_idx >= 0:
				var hy := skel.get_bone_global_pose(head_idx).origin.y
				heads_lo = minf(heads_lo, hy)
				heads_hi = maxf(heads_hi, hy)
		var stride := (hi - lo) * model_scale
		var natural := stride * 2.0 / a.length
		print("  ", clip, " len=", snappedf(a.length, 0.001), " stride=", snappedf(stride, 0.001),
			" natural=", snappedf(natural, 0.01), " head_y=", snappedf(heads_lo * model_scale, 0.01),
			"..", snappedf(heads_hi * model_scale, 0.01))
	anim.stop()
	remove_child(visual)
	visual.queue_free()
	await get_tree().process_frame

func _spawn_mobs() -> void:
	for id in ["cao_raivoso", "galo", "rato"]:
		var mob := SmallMob.new()
		mob.enemy_id = id
		add_child(mob)
		await get_tree().process_frame
		print("MOB ", id, " visual=", mob.rigged_visual != null, " zombie=", mob.zombie_visual)
	for id in ["javali_anciao", "avestruz", "cervo", "elefante", "iena", "minhocucu"]:
		var boss := GiantMob.new()
		boss.mob_id = id
		add_child(boss)
		await get_tree().process_frame
		print("BOSS ", id, " visual=", boss.rigged_visual != null)

func _collect(node: Node) -> Array[Node]:
	var out: Array[Node] = [node]
	for child in node.get_children():
		out.append_array(_collect(child))
	return out
