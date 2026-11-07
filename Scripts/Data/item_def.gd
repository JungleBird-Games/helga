class_name ItemDef
extends Resource

@export var id: StringName
@export var display_name: String = ""
@export var tags: Array[StringName] = []
@export var valid_states: Array[StringName] = [&"default"]

# state -> Array[Texture2D]; слои рисуются снизу вверх (0 = база, 1+ = оверлеи)
@export var state_layers: Dictionary = {}

func has_tag(t: StringName) -> bool:
	return tags.has(t)

func get_layers_for(state: StringName) -> Array:
	if state_layers.has(state):
		return state_layers[state]
	if state_layers.has(&"default"):
		return state_layers[&"default"]
	return []
