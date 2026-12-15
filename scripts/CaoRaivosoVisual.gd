class_name CaoRaivosoVisual
extends RiggedAnimalVisual

## Visual do Cão Raivoso (mob pequeno).
##
## O GLB Meshy estático foi rigado com a armadura do Wolf e traz Idle, Walk,
## Run (Gallop), Attack, Damage (HitReact) e Death. A frente é +Z e a origem
## fica no chão.

const MODEL_PATH := "res://assets/enemies/mobs/cao_raivoso/models/cao_raivoso.glb"

func _init() -> void:
	model_path = MODEL_PATH
	target_height = 1.0
	outline_width = 0.009
	# Velocidades naturais medidas no Godot pelo pé traseiro (m/s).
	walk_natural = 0.8
	run_natural = 1.81
	run_threshold = 1.4
	max_walk_playback = 2.2
	max_run_playback = 2.8
