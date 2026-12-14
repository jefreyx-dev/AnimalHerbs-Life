class_name AimPoseModifier
extends SkeletonModifier3D

## Posa procedural de "puxar a corda". O SkeletonModifier3D roda depois do
## AnimationPlayer e antes da pele, então a mira sobrepõe Idle/Walk sem precisar
## de um clipe de arco (a biblioteca UAL não tem um).
##
## As direções são em espaço do personagem: +X = esquerda, +Y = cima,
## +Z = frente. A conversão para o espaço do esqueleto é feita por quadro,
## porque o rig Mixamo entra girado dentro da Armature.

## Quem define a frente do personagem (o PlayerVisual).
var character: Node3D

## Posição de mundo da mão do arco depois da pose aplicada. O PlayerVisual lê
## isto para prender o arco: no `_process` dele o esqueleto ainda está na pose
## do AnimationPlayer (o modificador roda depois), então ler o osso ali daria a
## mão do Idle e o arco ficaria flutuando no quadril.
var aim_hand_world := Vector3.ZERO
var has_aim_hand := false

## Direções-alvo do eixo Y de cada osso (o osso aponta para os dedos).
const POSE := [
	["mixamorig_RightArm", Vector3(0.20, 0.16, 1.0)],
	["mixamorig_RightForeArm", Vector3(0.10, 0.08, 1.0)],
	["mixamorig_RightHand", Vector3(0.03, 0.02, 1.0)],
	["mixamorig_LeftArm", Vector3(0.85, 0.06, -0.25)],
	["mixamorig_LeftForeArm", Vector3(-0.80, 0.30, 0.30)],
	["mixamorig_LeftHand", Vector3(-0.60, 0.30, 0.30)],
]


func _process_modification() -> void:
	if influence <= 0.001 or character == null or not is_instance_valid(character):
		return
	var sk := get_skeleton()
	if sk == null:
		return
	var weight := clampf(influence, 0.0, 1.0)
	var char_basis := character.global_transform.basis.orthonormalized()
	var world_to_sk := sk.global_transform.basis.inverse()
	for entry in POSE:
		var index := sk.find_bone(entry[0] as String)
		if index < 0:
			continue
		var direction: Vector3 = entry[1]
		var target := (world_to_sk * (char_basis * direction.normalized())).normalized()
		if target.length_squared() < 1e-6:
			continue
		var pose := sk.get_bone_global_pose(index)
		var current := pose.basis.y.normalized()
		if current.dot(target) > 0.99999:
			continue
		var axis := current.cross(target)
		var angle := current.angle_to(target)
		if axis.length_squared() < 1e-8:
			# Opostos: qualquer eixo perpendicular serve.
			axis = current.cross(Vector3.RIGHT)
			if axis.length_squared() < 1e-8:
				axis = current.cross(Vector3.UP)
		var full := Quaternion(axis.normalized(), angle)
		var q := Quaternion.IDENTITY.slerp(full, weight)
		sk.set_bone_global_pose(index, Transform3D(Basis(q) * pose.basis, pose.origin))
		# Os filhos (antebraço/mão) precisam enxergar o pai já girado neste quadro.
		sk.force_update_bone_child_transform(index)
	# Guarda a mão do arco já na pose final para o PlayerVisual prender o arco.
	var hand_index := sk.find_bone("mixamorig_RightHand")
	if hand_index >= 0:
		aim_hand_world = sk.global_transform * sk.get_bone_global_pose(hand_index).origin
		has_aim_hand = true
