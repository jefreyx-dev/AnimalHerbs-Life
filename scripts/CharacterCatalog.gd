class_name CharacterCatalog
extends RefCounted

## Catálogo dos heróis selecionáveis. Cada entrada descreve o modelo, a camada
## de cabeça 2D (quando existe), a arma procedural e o combo de ataques.
##
## O rig de todos é o Mixamo (65 ossos), então o retarget, o twist dos braços e
## as poses procedurais funcionam igual para os três; o que muda é a malha, a
## escala final, a arma e os clipes de ataque.
##
## `attacks` lista os clipes em ordem de combo. `attack_speed` acompanha a
## duração de cada clipe (o terceiro golpe costuma ser mais pesado e mais lento).

const DEFAULT_ID := "archer"
const ORDER: Array[String] = ["archer", "axe", "tekko"]

const CHARACTERS := {
	"archer": {
		"name": "Arqueira da Floresta",
		"short": "Arqueira",
		"portrait": "res://assets/characters/archer/portrait.png",
		"model": "res://assets/characters/archer/archer.glb",
		"head_atlas": "res://assets/characters/archer/head/head_atlas.png",
		"head_mask": "res://assets/characters/archer/head/head_hair_mask.png",
		"target_height": 1.78,
		"weapon": "bow",
		"attacks": ["Sword_Attack"],
		"attack_speed": [2.2],
		"attack_damage": [28.0],
		"attack_stamina": [10.0],
		"attack_range": 1.15,
		"braid": false,
		"tail": false,
		"description": "Arco, mira e flecha",
	},
	"axe": {
		"name": "Guerreira do Machado",
		"short": "Machado",
		"portrait": "res://assets/characters/axe/portrait.png",
		"model": "res://assets/characters/axe/axe.glb",
		"head_atlas": "res://assets/characters/axe/head/head_atlas.png",
		"head_mask": "res://assets/characters/axe/head/head_hair_mask.png",
		"target_height": 1.78,
		"weapon": "axe",
		# Combo de três golpes: corte diagonal -> estocada baixa -> giro carregado.
		"attacks": ["Stepping_Diagonal_Chop", "Low_Lunging_Strike",
			"Charged_Spinning_Attack"],
		"attack_speed": [2.0, 1.9, 2.2],
		"attack_damage": [24.0, 28.0, 38.0],
		"attack_stamina": [8.0, 9.0, 14.0],
		"attack_range": 1.30,
		"braid": true,
		"tail": false,
		"description": "Machado duplo, combo de 3",
	},
	"tekko": {
		"name": "Esquilo Tekko",
		"short": "Tekko",
		"portrait": "res://assets/characters/tekko/portrait.png",
		"model": "res://assets/characters/tekko/tekko.glb",
		"head_atlas": "",
		"head_mask": "",
		"target_height": 1.55,
		"weapon": "tekko",
		# Jab -> cruzado -> giro de garras como finalizador.
		"attacks": ["Punch_Jab", "Punch_Cross", "Charged_Spinning_Attack"],
		"attack_speed": [2.4, 2.3, 2.2],
		"attack_damage": [16.0, 20.0, 30.0],
		"attack_stamina": [6.0, 7.0, 12.0],
		"attack_range": 1.05,
		"braid": false,
		"tail": true,
		"description": "Garra tekko, golpes rápidos",
	},
}


static func has_character(id: String) -> bool:
	return CHARACTERS.has(id)


static func get_character(id: String) -> Dictionary:
	if CHARACTERS.has(id):
		return CHARACTERS[id]
	return CHARACTERS[DEFAULT_ID]


static func default_id() -> String:
	return DEFAULT_ID


static func character_name(id: String) -> String:
	return str(get_character(id)["name"])


static func short_name(id: String) -> String:
	return str(get_character(id)["short"])


static func attacks(id: String) -> Array:
	return get_character(id)["attacks"]


static func attack_count(id: String) -> int:
	return attacks(id).size()
