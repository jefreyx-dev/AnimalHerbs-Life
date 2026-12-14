class_name ArmPoseModifier
extends SkeletonModifier3D

## Pequeno ajuste de leitura dos braços: afasta os braços do tronco e inclina
## um pouco para frente, para a capa não cobrir o braço direito e o arco no
## Idle/Walk. É procedural (roda depois do AnimationPlayer) e some na mira, que
## tem pose própria (AimPoseModifier).
##
## Direções em espaço do personagem: +X = esquerda, +Y = cima, +Z = frente.

## Quem define a frente do personagem (o PlayerVisual).
var character: Node3D

## Abdução (para fora do tronco) e inclinação para frente, em graus.
## A inclinação fica baixa para a aba da ombreira não descolar da frente do
## ombro; a abdução é o que tira o braço de trás da capa.
var abduct_deg := 4.0
var forward_deg := 3.0

const BONES := ["mixamorig_LeftArm", "mixamorig_RightArm"]


func _process_modification() -> void:
	if influence <= 0.001 or character == null or not is_instance_valid(character):
		return
	var sk := get_skeleton()
	if sk == null:
		return
	var weight := clampf(influence, 0.0, 1.0)
	var char_basis := character.global_transform.basis.orthonormalized()
	var world_to_sk := sk.global_transform.basis.orthonormalized().inverse()
	var fwd := (world_to_sk * (char_basis * Vector3(0, 0, 1))).normalized()
	var right := (world_to_sk * (char_basis * Vector3(1, 0, 0))).normalized()
	for bone_name in BONES:
		var index := sk.find_bone(bone_name)
		if index < 0:
			continue
		var side := 1.0 if bone_name.ends_with("LeftArm") else -1.0
		var full := Quaternion(fwd, deg_to_rad(abduct_deg) * side) \
			* Quaternion(right, deg_to_rad(-forward_deg))
		var q := Quaternion.IDENTITY.slerp(full, weight)
		var pose := sk.get_bone_global_pose(index)
		sk.set_bone_global_pose(index, Transform3D(Basis(q) * pose.basis, pose.origin))
		sk.force_update_bone_child_transform(index)
