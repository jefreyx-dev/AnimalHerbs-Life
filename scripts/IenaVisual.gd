class_name IenaVisual
extends RiggedAnimalVisual

## Visual do chefe Hiena Florida.
##
## GLB Meshy estático rigado com a armadura do Wolf. Os clipes são Idle, Walk,
## Run (Gallop), Attack, Damage e Death.

const MODEL_PATH := "res://assets/enemies/boss/iena/models/iena.glb"

func _init() -> void:
	model_path = MODEL_PATH
	target_height = 2.1
	outline_width = 0.014
	walk_natural = 1.68
	run_natural = 3.79
	run_threshold = 2.0
	max_walk_playback = 2.2
	max_run_playback = 1.8
