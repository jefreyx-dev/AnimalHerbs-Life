class_name CervoVisual
extends RiggedAnimalVisual

## Visual do chefe Cervo-Ancião.
##
## GLB Meshy estático rigado com a armadura do Deer. Os clipes são Idle, Walk,
## Run (Gallop), Attack (cabeçada), Damage e Death.

const MODEL_PATH := "res://assets/enemies/boss/cervo/models/cervo.glb"

func _init() -> void:
	model_path = MODEL_PATH
	target_height = 2.5
	outline_width = 0.014
	walk_natural = 1.12
	run_natural = 3.66
	run_threshold = 2.0
	max_walk_playback = 2.2
	max_run_playback = 1.8
