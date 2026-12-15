class_name ElefanteVisual
extends RiggedAnimalVisual

## Visual do chefe Elefante do Pântano.
##
## GLB Meshy estático rigado com a armadura do Bull. Os clipes são Idle, Walk,
## Run (Gallop), Attack (cabeçada), Damage e Death.

const MODEL_PATH := "res://assets/enemies/boss/elefante/models/elefante.glb"

func _init() -> void:
	model_path = MODEL_PATH
	target_height = 2.9
	outline_width = 0.016
	walk_natural = 1.49
	run_natural = 3.92
	run_threshold = 2.0
	max_walk_playback = 2.0
	max_run_playback = 1.2
