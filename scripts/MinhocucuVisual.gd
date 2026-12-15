class_name MinhocucuVisual
extends RiggedAnimalVisual

## Visual do chefe Minhocuçu, a serpente gigante enrolada.
##
## GLB Meshy estático rigado com a cadeia de espinha/cabeça do Wolf. A base de
## terra fica presa a um osso estático; o corpo balança, ataca e tomba. Os
## clipes são Idle, Walk, Run, Attack, Damage e Death.

const MODEL_PATH := "res://assets/enemies/boss/minhocucu/models/minhocucu.glb"

func _init() -> void:
	model_path = MODEL_PATH
	target_height = 2.2
	outline_width = 0.014
	walk_natural = 0.8
	run_natural = 1.8
	run_threshold = 1.7
	max_walk_playback = 1.8
	max_run_playback = 2.0
