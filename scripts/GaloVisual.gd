class_name GaloVisual
extends RiggedAnimalVisual

## Visual do Galo Zumbi (mob pequeno).
##
## GLB Meshy estático rigado com uma armadura bípede derivada do Fox. Os
## clipes são Idle, Walk, Run (Gallop), Attack, Damage e Death.

const MODEL_PATH := "res://assets/enemies/mobs/galo/models/galo.glb"

func _init() -> void:
	model_path = MODEL_PATH
	target_height = 1.05
	outline_width = 0.010
	walk_natural = 0.25
	run_natural = 0.94
	run_threshold = 1.0
	max_walk_playback = 2.8
	max_run_playback = 3.2
