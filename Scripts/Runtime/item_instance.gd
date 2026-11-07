class_name ItemInstance
extends RefCounted

var def: ItemDef
var state: StringName
var count: int

func _init(p_def: ItemDef, p_state: StringName = &"default", p_count: int = 1) -> void:
	def = p_def
	state = p_state
	count = p_count

func can_merge_with(other: ItemInstance) -> bool:
	return other != null and other.def == def and other.state == state
