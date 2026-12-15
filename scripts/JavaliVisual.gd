class_name JavaliVisual
extends RiggedAnimalVisual

## Visual do chefe Javali Cogumelo.
##
## O GLB foi rigado no Blender a partir da armadura do Bull e traz seis clipes:
## Idle, Walk, Run (Gallop), Attack (Headbutt), Damage (HitReact) e Death.
## A locomoção escolhe o clipe pela velocidade e escala o playback para o passo
## não patinar; ataque e dano são one-shots que devolvem ao clipe de base.

const MODEL_PATH := "res://assets/enemies/boss/javali/models/javali.glb"

func _init() -> void:
	model_path = MODEL_PATH
	target_height = 2.1
	outline_width = 0.014
	# Velocidades naturais medidas em Godot pelo pé da frente (m/s).
	walk_natural = 0.76
	run_natural = 1.87
	run_threshold = 2.2
