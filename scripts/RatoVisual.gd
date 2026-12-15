class_name RatoVisual
extends RiggedAnimalVisual

## Visual do Rato Zumbi (mob pequeno).
##
## GLB Meshy estático rigado com a armadura do Fox. Os clipes são Idle, Walk,
## Run (Gallop), Attack, Damage e Death.

const MODEL_PATH := "res://assets/enemies/mobs/rato/models/rato.glb"

func _init() -> void:
	model_path = MODEL_PATH
	target_height = 0.58
	outline_width = 0.008
	walk_natural = 0.46
	run_natural = 1.05
	run_threshold = 1.0
	max_walk_playback = 2.6
	max_run_playback = 3.2
