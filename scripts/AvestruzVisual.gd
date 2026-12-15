class_name AvestruzVisual
extends RiggedAnimalVisual

## Visual do chefe Avestruz Herbívoro.
##
## GLB Meshy estático rigado com uma armadura bípede derivada do Deer. Os
## clipes são Idle, Walk, Run (Gallop), Attack (chute), Damage e Death.

const MODEL_PATH := "res://assets/enemies/boss/avestruz/models/avestruz.glb"

func _init() -> void:
	model_path = MODEL_PATH
	target_height = 2.4
	outline_width = 0.014
	walk_natural = 0.53
	run_natural = 3.27
	run_threshold = 2.0
	max_walk_playback = 2.2
	max_run_playback = 2.0
