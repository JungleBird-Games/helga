extends Node

func _ready() -> void:
	_register_fish(
		&"cod", "Cod",
		"res://Sprites/cod_raw.png",
		"res://Sprites/cod_chop.png",
		"res://Sprites/cod_cooked.png",
        "res://Sprites/cod_burnt.png"
	)
	_register_fish(
		&"herring", "Herring",
		"res://Sprites/herring_raw.png",
		"res://Sprites/herring_chop.png",
		"res://Sprites/herring_cooked.png",
        "res://Sprites/herring_burnt.png"
	)

func _register_fish(id: StringName, name: String,
		raw_p: String, chop_p: String, cooked_p: String, burnt_p: String) -> void:
	var d := ItemDef.new()
	d.id = id
	d.display_name = name
	d.tags = [&"fish", &"meat"]
	d.valid_states = [&"raw", &"chopped", &"cooked", &"burnt"]

	# Для каждого состояния можно задать несколько слоёв (0 — база, 1+ — оверлеи).
	d.state_layers = {
		&"raw":     [load(raw_p)],
		&"chopped": [load(raw_p), load(chop_p)],
		&"cooked":  [load(cooked_p)],
		&"burnt":   [load(burnt_p)],
	}
	ItemDB.register(d)
