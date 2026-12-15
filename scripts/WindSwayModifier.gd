class_name WindSwayModifier
extends SkeletonModifier3D

## Balanço procedural de uma corrente de ossos (rabo do esquilo). Roda depois do
## AnimationPlayer e soma um giro de vento em espaço de mundo, sem clipe: os
## clipes do Mixamo não têm trilhas para os ossos extras do rabo.
##
## O giro é aplicado na pose global do osso, então a corrente acumula (Tail +
## Tail2) e o rabo abre/fecha como uma cauda de verdade.

## Quem define a frente do personagem (o PlayerVisual).
var character: Node3D

## Ossos do Godot (o ":" do glTF vira "_" no Skeleton3D).
var bones: Array = []

## Amplitude base em graus; cada osso da corrente ganha um pouco mais.
var amplitude_deg := 2.6
var speed := 1.5

var _time := 0.0


func _process_modification() -> void:
	if influence <= 0.001 or character == null or not is_instance_valid(character):
		return
	var sk := get_skeleton()
	if sk == null:
		return
	var char_basis := character.global_transform.basis.orthonormalized()
	var world_to_sk := sk.global_transform.basis.orthonormalized().inverse()
	var right := (world_to_sk * (char_basis * Vector3(1.0, 0.0, 0.0))).normalized()
	var fwd := (world_to_sk * (char_basis * Vector3(0.0, 0.0, 1.0))).normalized()
	_time += maxf(get_process_delta_time(), 0.0)
	var weight := clampf(influence, 0.0, 1.0)
	for i in bones.size():
		var index := sk.find_bone(str(bones[i]))
		if index < 0:
			continue
		var phase := _time * speed + float(i) * 1.25
		var back := sin(phase) * 0.7 + sin(phase * 2.3 + 0.4) * 0.3
		var side := cos(phase * 1.3 + 0.7)
		var amp := amplitude_deg * (1.0 + 0.55 * float(i)) * weight
		var q := Quaternion(right, deg_to_rad(amp) * back) \
			* Quaternion(fwd, deg_to_rad(amp * 0.55) * side)
		var pose := sk.get_bone_global_pose(index)
		sk.set_bone_global_pose(index,
			Transform3D(Basis(q) * pose.basis, pose.origin))
		sk.force_update_bone_child_transform(index)
