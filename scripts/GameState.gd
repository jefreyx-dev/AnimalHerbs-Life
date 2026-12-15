extends Node

## Global game state, inventory, cultivation, HerbBeast storage, and Jade Cocoon-style DNA fusion.

signal inventory_changed
signal herbbeasts_changed
signal cultivation_changed
signal debug_hitbox_toggled(visible: bool)

const RANKS: Array[String] = ["E", "D", "C", "B", "A", "S"]

## Efeitos de fusão por DNA. Cada animal dropa um item `dna_<animal_id>` e a
## fusão aplica nome, genes e uma skill temática. O fallback é a cobra coral.
const DNA_FUSION_SPECS := {
	"tiger": {
		"suffix": "Tigre",
		"skill": "Garra da Selva",
		"power": 34,
		"secondary": Color(0.95, 0.56, 0.16),
		"genes": {"head_shape": "fanged", "limb_style": "claws"},
	},
	"cobra_coral": {
		"suffix": "Coral",
		"skill": "Presa Venenosa",
		"power": 32,
		"primary": Color(0.92, 0.18, 0.18),
		"genes": {"body_shape": "serpent", "limb_style": "vines"},
	},
	"javali": {
		"suffix": "Javali",
		"skill": "Investida de Presas",
		"power": 38,
		"primary": Color(0.42, 0.26, 0.16),
		"secondary": Color(0.72, 0.34, 0.20),
		"genes": {"head_shape": "fanged"},
	},
	"cao": {
		"suffix": "Cão",
		"skill": "Mordida Raivosa",
		"power": 30,
		"primary": Color(0.34, 0.27, 0.22),
		"genes": {"head_shape": "fanged", "limb_style": "claws"},
	},
	"galo": {
		"suffix": "Galo",
		"skill": "Bicada Sangrenta",
		"power": 28,
		"secondary": Color(0.82, 0.22, 0.16),
		"genes": {"head_shape": "beaked"},
	},
	"rato": {
		"suffix": "Rato",
		"skill": "Roída Contagiante",
		"power": 26,
		"secondary": Color(0.72, 0.54, 0.50),
		"genes": {"head_shape": "fanged", "limb_style": "claws"},
	},
	"avestruz": {
		"suffix": "Avestruz",
		"skill": "Chute Atordoante",
		"power": 40,
		"primary": Color(0.40, 0.58, 0.24),
		"genes": {"limb_style": "long_legs"},
	},
	"cervo": {
		"suffix": "Cervo",
		"skill": "Galhada de Espinhos",
		"power": 36,
		"primary": Color(0.36, 0.48, 0.22),
		"genes": {"head_shape": "antlers"},
	},
	"elefante": {
		"suffix": "Elefante",
		"skill": "Marreta de Presas",
		"power": 44,
		"primary": Color(0.24, 0.52, 0.62),
		"genes": {"body_shape": "heavy"},
	},
	"iena": {
		"suffix": "Hiena",
		"skill": "Risada Carniceira",
		"power": 34,
		"secondary": Color(0.86, 0.66, 0.20),
		"genes": {"head_shape": "fanged"},
	},
	"minhocucu": {
		"suffix": "Minhocuçu",
		"skill": "Engolir Podre",
		"power": 42,
		"primary": Color(0.34, 0.52, 0.20),
		"genes": {"body_shape": "serpent", "limb_style": "vines"},
	},
}

var time_scale_multiplier: float = 60.0 # Prototype: 10 real-world minutes = 10 seconds
var debug_hitboxes_visible: bool = false

var player_hp: float = 100.0
var player_max_hp: float = 100.0
var player_stamina: float = 100.0
var player_max_stamina: float = 100.0
var player_return_pos: Vector3 = Vector3(0, 0.5, 4)

# Aparência escolhida na criação. A flag evita reabrir a tela na mesma partida
# (ex.: depois de voltar da batalha); ainda não há save entre processos.
var character_created: bool = false
var appearance_character: String = CharacterCatalog.default_id()
var appearance_gender: String = "male"
var appearance_height: float = 1.0
var appearance_build: float = 1.0
var appearance_hair_color: Color = Color.WHITE

var inventory: Array[Dictionary] = []
var hotbar_slots: Array[int] = [0, 1, 2, 3]
var selected_hotbar_slot: int = 0

var active_herbbeasts: Array[Dictionary] = [] # Up to 2 for Turn Battle (index 0 follows in exploration)
var vivarium_herbbeasts: Array[Dictionary] = []

var cultivation_beds: Array[Dictionary] = []

var battle_context: Dictionary = {
	"active": false,
	"enemies": [],
	"surprise_turn": false,
	"surprise_damage_ratio": 0.0,
	"source_mob_id": ""
}

func _ready() -> void:
	_init_starting_data()

func _init_starting_data() -> void:
	inventory = [
		{"id": "seed_jaca", "name": "Semente de Jaca-Pau", "type": "seed", "plant_id": "jaca_pau", "rank": "B", "count": 2, "icon": "icon_seed"},
		{"id": "sap_sacred", "name": "Seiva da Raiz da Árvore Sagrada", "type": "sap", "count": 6, "icon": "icon_sap"},
		{"id": "fertilizer", "name": "Adubo Curtido", "type": "fertilizer", "count": 4, "icon": "icon_fertilizer"},
		{"id": "dna_tiger", "name": "DNA de Tigre", "type": "dna", "animal_id": "tiger", "rank": "A", "count": 1, "icon": "icon_dna"},
		{"id": "seed_strawberry", "name": "Semente de Morango", "type": "seed", "plant_id": "morango", "rank": "C", "count": 1, "icon": "icon_seed"},
		{"id": "dna_coral", "name": "DNA de Cobra Coral", "type": "dna", "animal_id": "cobra_coral", "rank": "B", "count": 1, "icon": "icon_dna"},
		{"id": "resonance_crystal", "name": "Cristal de Ressonância", "type": "crystal", "count": 1, "icon": "icon_crystal"},
	]

	active_herbbeasts = [
		create_herbbeast("jaca_pau", "B", 1, ""),
	]

	cultivation_beds = [
		{"occupied": false, "plant_id": "", "rank": "D", "stage": 0, "water": 0, "fertilizer": 0, "timer": 0.0, "ready_for_next": false},
		{"occupied": false, "plant_id": "", "rank": "D", "stage": 0, "water": 0, "fertilizer": 0, "timer": 0.0, "ready_for_next": false},
		{"occupied": false, "plant_id": "", "rank": "D", "stage": 0, "water": 0, "fertilizer": 0, "timer": 0.0, "ready_for_next": false},
	]

func _process(delta: float) -> void:
	var changed := false
	for bed in cultivation_beds:
		if bed["occupied"] and bed["stage"] < 3 and not bed["ready_for_next"]:
			if bed["timer"] > 0.0:
				bed["timer"] = maxf(0.0, bed["timer"] - delta)
				if bed["timer"] <= 0.0:
					bed["ready_for_next"] = true
					changed = true
	if changed:
		cultivation_changed.emit()

func toggle_debug_hitboxes() -> void:
	debug_hitboxes_visible = not debug_hitboxes_visible
	debug_hitbox_toggled.emit(debug_hitboxes_visible)

func add_item(item_id: String, item_name: String, item_type: String, count: int = 1, extra: Dictionary = {}) -> void:
	for item in inventory:
		if item["id"] == item_id:
			item["count"] += count
			inventory_changed.emit()
			return
	var entry := {
		"id": item_id,
		"name": item_name,
		"type": item_type,
		"count": count,
		"icon": _icon_for_type(item_type)
	}
	for k in extra.keys():
		entry[k] = extra[k]
	inventory.append(entry)
	inventory_changed.emit()

func consume_item(item_id: String, count: int = 1) -> bool:
	for i in range(inventory.size()):
		if inventory[i]["id"] == item_id and inventory[i]["count"] >= count:
			inventory[i]["count"] -= count
			if inventory[i]["count"] <= 0:
				inventory.remove_at(i)
			inventory_changed.emit()
			return true
	return false

func get_item_count(item_id: String) -> int:
	for item in inventory:
		if item["id"] == item_id:
			return int(item["count"])
	return 0

func _icon_for_type(t: String) -> String:
	match t:
		"seed": return "icon_seed"
		"sap": return "icon_sap"
		"fertilizer", "dung": return "icon_fertilizer"
		"dna": return "icon_dna"
		"crystal": return "icon_crystal"
		_: return "icon_herbbeast"

func plant_seed_in_bed(bed_idx: int, seed_item_id: String) -> bool:
	if bed_idx < 0 or bed_idx >= cultivation_beds.size():
		return false
	var bed: Dictionary = cultivation_beds[bed_idx]
	if bed["occupied"]:
		return false
	var plant_id := "jaca_pau"
	var rank := "C"
	for item in inventory:
		if item["id"] == seed_item_id:
			plant_id = item.get("plant_id", "jaca_pau")
			rank = item.get("rank", "C")
			break
	if not consume_item(seed_item_id, 1):
		return false
	bed["occupied"] = true
	bed["plant_id"] = plant_id
	bed["rank"] = rank
	bed["stage"] = 0
	bed["water"] = 0
	bed["fertilizer"] = 0
	bed["timer"] = _growth_time_for_rank(rank)
	bed["ready_for_next"] = false
	cultivation_changed.emit()
	return true

func care_for_bed(bed_idx: int, use_sap: bool, use_fertilizer: bool) -> bool:
	if bed_idx < 0 or bed_idx >= cultivation_beds.size():
		return false
	var bed: Dictionary = cultivation_beds[bed_idx]
	if not bed["occupied"] or bed["stage"] >= 3:
		return false
	var acted := false
	if use_sap and bed["water"] < 3 and consume_item("sap_sacred", 1):
		bed["water"] += 1
		acted = true
	if use_fertilizer and bed["fertilizer"] < 3 and consume_item("fertilizer", 1):
		bed["fertilizer"] += 1
		acted = true
	if acted:
		# Speed up prototype growth slightly when cared for
		bed["timer"] = maxf(0.0, bed["timer"] - 2.0)
		if bed["water"] >= 1 and (bed["stage"] == 0 or bed["fertilizer"] >= 1):
			bed["stage"] += 1
			bed["water"] = 0
			bed["fertilizer"] = 0
			bed["ready_for_next"] = false
			if bed["stage"] < 3:
				bed["timer"] = _growth_time_for_rank(bed["rank"])
		cultivation_changed.emit()
	return acted

func harvest_bed_to_herbbeast(bed_idx: int) -> Dictionary:
	if bed_idx < 0 or bed_idx >= cultivation_beds.size():
		return {}
	var bed: Dictionary = cultivation_beds[bed_idx]
	if not bed["occupied"] or bed["stage"] < 3:
		return {}
	var hb := create_herbbeast(bed["plant_id"], bed["rank"], 3, "")
	if active_herbbeasts.size() < 2:
		active_herbbeasts.append(hb)
	else:
		vivarium_herbbeasts.append(hb)
	bed["occupied"] = false
	bed["plant_id"] = ""
	bed["stage"] = 0
	cultivation_changed.emit()
	herbbeasts_changed.emit()
	return hb

func _growth_time_for_rank(rank: String) -> float:
	var idx := RANKS.find(rank)
	if idx == -1:
		idx = 1
	# Real game: 10..35 mins; prototype scaled by time_scale_multiplier (e.g. 5..12s)
	return (300.0 + idx * 120.0) / time_scale_multiplier

func create_herbbeast(plant_id: String, rank: String, level: int, animal_dna: String) -> Dictionary:
	var is_jaca := plant_id == "jaca_pau"
	var base_name := "Jaca-Pau" if is_jaca else "Morango-Espinho"
	var primary := Color(0.32, 0.68, 0.28) if is_jaca else Color(0.82, 0.24, 0.34)
	var secondary := Color(0.54, 0.38, 0.20) if is_jaca else Color(0.24, 0.62, 0.30)
	var skills: Array[Dictionary] = []
	if is_jaca:
		skills = [
			{"name": "Espinho Pesado", "rank": rank, "power": 24, "mutant_bonus": 0.0, "locked": false},
			{"name": "Casca Protetora", "rank": _shift_rank(rank, -1), "power": 18, "mutant_bonus": 0.0, "locked": false},
		]
	else:
		skills = [
			{"name": "Chicote Ácido", "rank": rank, "power": 22, "mutant_bonus": 0.0, "locked": false},
			{"name": "Néctar Tóxico", "rank": _shift_rank(rank, -1), "power": 20, "mutant_bonus": 0.0, "locked": false},
		]

	var hb := {
		"uid": str(randi()),
		"name": base_name,
		"plant_id": plant_id,
		"animal_dna": animal_dna,
		"level": level,
		"fusion_count": 0,
		"rank": rank,
		"hp": 90 + level * 25,
		"max_hp": 90 + level * 25,
		"skills": skills,
		"genes": {
			"body_shape": "trunk" if is_jaca else "bulb",
			"head_shape": "spiky" if is_jaca else "round",
			"limb_style": "roots",
			"primary_color": primary,
			"secondary_color": secondary,
			"scale_mod": 0.8 + level * 0.2
		}
	}
	return hb

func fuse_herbbeast_with_dna(hb_index: int, dna_item_id: String, use_crystal: bool) -> Dictionary:
	if hb_index < 0 or hb_index >= active_herbbeasts.size():
		return {}
	var hb: Dictionary = active_herbbeasts[hb_index]
	if hb["level"] < 3:
		return {}
	var animal_id := "tiger"
	var dna_rank := "A"
	for item in inventory:
		if item["id"] == dna_item_id:
			animal_id = item.get("animal_id", "tiger")
			dna_rank = item.get("rank", "A")
			break
	if not consume_item(dna_item_id, 1):
		return {}
	if use_crystal:
		use_crystal = consume_item("resonance_crystal", 1)

	hb["animal_dna"] = animal_id
	hb["fusion_count"] += 1
	var spec: Dictionary = DNA_FUSION_SPECS.get(animal_id, DNA_FUSION_SPECS["cobra_coral"])
	hb["name"] = hb["name"] + "-" + str(spec["suffix"])
	var genes: Dictionary = hb["genes"]
	for gene_key in spec.get("genes", {}):
		genes[gene_key] = spec["genes"][gene_key]
	if spec.has("primary"):
		genes["primary_color"] = genes["primary_color"].lerp(spec["primary"], 0.5)
	if spec.has("secondary"):
		genes["secondary_color"] = genes["secondary_color"].lerp(spec["secondary"], 0.5)
	hb["skills"].append({
		"name": str(spec["skill"]),
		"rank": dna_rank,
		"power": int(spec["power"]),
		"mutant_bonus": 0.0,
		"locked": use_crystal,
	})

	if hb["skills"].size() > 2:
		# Keep strongest/latest 2 combat skills per plant-beast spec
		hb["skills"] = hb["skills"].slice(hb["skills"].size() - 2, hb["skills"].size())

	hb["max_hp"] += 55
	hb["hp"] = hb["max_hp"]
	herbbeasts_changed.emit()
	return hb

func fuse_two_herbbeasts(idx_a: int, idx_b: int, use_crystal: bool) -> Dictionary:
	if idx_a == idx_b or idx_a < 0 or idx_b < 0 or idx_a >= active_herbbeasts.size() or idx_b >= active_herbbeasts.size():
		return {}
	var a: Dictionary = active_herbbeasts[idx_a]
	var b: Dictionary = active_herbbeasts[idx_b]
	if use_crystal:
		use_crystal = consume_item("resonance_crystal", 1)

	var combined_skills: Array[Dictionary] = []
	var pool: Array[Dictionary] = a["skills"] + b["skills"]
	pool.shuffle()
	for s_idx in range(mini(2, pool.size())):
		var sk: Dictionary = pool[s_idx].duplicate()
		if s_idx == 0 and use_crystal:
			sk["locked"] = true
		else:
			# Cross-fusion RNG: skill can drop in rank (e.g. S -> D or C), gaining Mutant Potential bonus
			var old_rank_i := RANKS.find(sk["rank"])
			if old_rank_i > 1 and randf() < 0.65:
				var drop := randi_range(1, mini(3, old_rank_i))
				var new_rank_i := maxi(0, old_rank_i - drop)
				sk["rank"] = RANKS[new_rank_i]
				# Larger drop => higher mutant bonus chance (e.g., S->D > S->C)
				sk["mutant_bonus"] = 0.04 * float(drop) + 0.02 * float(old_rank_i)
		if a["fusion_count"] + b["fusion_count"] >= 2 and randf() < 0.35:
			sk["rank"] = "S"
		combined_skills.append(sk)

	var child := {
		"uid": str(randi()),
		"name": a["name"].split("-")[0] + "x" + b["name"].split("-")[0],
		"plant_id": a["plant_id"],
		"animal_dna": b["animal_dna"],
		"level": 3,
		"fusion_count": a["fusion_count"] + b["fusion_count"] + 1,
		"rank": RANKS[clampi(maxi(RANKS.find(a["rank"]), RANKS.find(b["rank"])), 0, RANKS.size() - 1)],
		"hp": int((a["max_hp"] + b["max_hp"]) * 0.65),
		"max_hp": int((a["max_hp"] + b["max_hp"]) * 0.65),
		"skills": combined_skills,
		"genes": {
			"body_shape": a["genes"]["body_shape"] if randf() < 0.5 else b["genes"]["body_shape"],
			"head_shape": b["genes"]["head_shape"] if randf() < 0.5 else a["genes"]["head_shape"],
			"limb_style": a["genes"]["limb_style"],
			"primary_color": a["genes"]["primary_color"].lerp(b["genes"]["primary_color"], 0.5),
			"secondary_color": a["genes"]["secondary_color"].lerp(b["genes"]["secondary_color"], 0.5),
			"scale_mod": clampf((a["genes"]["scale_mod"] + b["genes"]["scale_mod"]) * 0.55, 0.9, 1.8)
		}
	}

	var first := mini(idx_a, idx_b)
	var second := maxi(idx_a, idx_b)
	active_herbbeasts.remove_at(second)
	active_herbbeasts.remove_at(first)
	active_herbbeasts.insert(0, child)
	herbbeasts_changed.emit()
	return child

func try_trigger_mutant_rank_ups() -> Array[String]:
	var logs: Array[String] = []
	for hb in active_herbbeasts:
		for sk in hb["skills"]:
			var bonus: float = sk.get("mutant_bonus", 0.0)
			if bonus > 0.0 and randf() < bonus:
				var idx := RANKS.find(sk["rank"])
				if idx < RANKS.size() - 1:
					var old_r: String = sk["rank"]
					sk["rank"] = RANKS[idx + 1]
					sk["power"] += 6
					logs.append("%s: %s mutou de Rank %s -> %s!" % [hb["name"], sk["name"], old_r, sk["rank"]])
	return logs

func _shift_rank(rank: String, delta: int) -> String:
	var idx := RANKS.find(rank)
	if idx == -1:
		idx = 1
	return RANKS[clampi(idx + delta, 0, RANKS.size() - 1)]
