class_name CraftingStation
extends Node

signal crafted(recipe: RecipeDef, result: ItemDef)

@export_range(1, 12, 1) var input_slot_count: int = 3
@export var recipes: Array[RecipeDef] = []

var inputs: SlotContainer
var output: SlotContainer
var pending_recipe: RecipeDef
var _processing: bool = false

func _ready() -> void:
	inputs = SlotContainer.new()
	inputs.name = "Inputs"
	add_child(inputs)
	inputs.setup(input_slot_count, 1)
	inputs.changed.connect(_try_craft)

	output = SlotContainer.new()
	output.name = "Output"
	add_child(output)
	output.setup(1, 1)
	output.changed.connect(_on_output_changed)

## Рецепт только резервирует ингредиенты. Они остаются на станции до получения результата.
func _try_craft() -> void:
	if _processing or pending_recipe != null or output.get_item(0) != null:
		return
	var ingredients := inputs.get_items_as_array()
	if ingredients.is_empty():
		return
	var recipe := CraftingSystem.find_recipe(recipes, ingredients)
	if recipe == null:
		return

	pending_recipe = recipe
	inputs.locked = true
	var remaining := output.add_item(recipe.output, 1, 0)
	if remaining > 0:
		pending_recipe = null
		inputs.locked = false
		return
	crafted.emit(recipe, recipe.output)

## Как только выходной предмет действительно забрали, расходуем зарезервированные ингредиенты.
func _on_output_changed() -> void:
	if pending_recipe == null or output.get_item(0) != null or _processing:
		return
	_processing = true
	inputs.locked = false
	for i in range(inputs.slot_count):
		if inputs.get_item(i) != null:
			inputs.take_item(i, inputs.get_amount(i))
	pending_recipe = null
	_processing = false

func has_ready_output() -> bool:
	return output != null and output.get_item(0) != null
