extends Node

var defs: Dictionary = {}   # StringName -> ItemDef

func register(def: ItemDef) -> void:
	defs[def.id] = def

func get_def(id: StringName) -> ItemDef:
	return defs.get(id)
