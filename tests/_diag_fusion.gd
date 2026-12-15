extends Node

const CASES := {
	"dna_tiger": "tiger",
	"dna_coral": "cobra_coral",
	"dna_javali": "javali",
	"dna_cao": "cao",
	"dna_galo": "galo",
	"dna_rato": "rato",
	"dna_avestruz": "avestruz",
	"dna_cervo": "cervo",
	"dna_elefante": "elefante",
	"dna_iena": "iena",
	"dna_minhocucu": "minhocucu",
}

func _ready() -> void:
	for dna_id in CASES:
		GameState.active_herbbeasts = [GameState.create_herbbeast("jaca_pau", "B", 3, "")]
		GameState.add_item(dna_id, "DNA de Teste", "dna", 1,
			{"animal_id": CASES[dna_id], "rank": "B"})
		var hb: Dictionary = GameState.fuse_herbbeast_with_dna(0, dna_id, false)
		print("FUSION ", dna_id, " ok=", not hb.is_empty(),
			" name=", hb.get("name", "?"),
			" last_skill=", hb.get("skills", [{}])[-1].get("name", "?"))
	get_tree().quit()
