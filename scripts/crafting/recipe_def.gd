class_name RecipeDef
extends Resource

## Рецепт — точный набор ингредиентов. Порядок не имеет значения.
@export var id: StringName
@export var inputs: Array[ItemDef] = []
@export var output: ItemDef

func matches(items: Array[ItemDef]) -> bool:
	if output == null or inputs.size() != items.size() or inputs.is_empty():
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
