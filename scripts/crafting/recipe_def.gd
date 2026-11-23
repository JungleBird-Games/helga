class_name RecipeDef
extends Resource

## Точный набор ингредиентов -> один результат. Порядок ингредиентов не важен.
@export var id: StringName
@export var inputs: Array[ItemDef] = []
@export var output: ItemDef

func matches(items: Array[ItemDef]) -> bool:
	if output == null or inputs.is_empty() or inputs.size() != items.size():
		return false
	var required: Dictionary = {}
	var supplied: Dictionary = {}
	for item in inputs:
		if item == null:
			return false
		required[item.id] = int(required.get(item.id, 0)) + 1
	for item in items:
		if item == null:
			return false
		supplied[item.id] = int(supplied.get(item.id, 0)) + 1
	return required == supplied
