class_name CraftingStation
extends Node

signal crafted(recipe: RecipeDef, result: ItemDef)

@export_range(1, 12, 1) var input_slot_count: int = 3
@export var recipes: Array[RecipeDef] = []

var inputs: SlotContainer
var output: SlotContainer
var _crafting: bool = false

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

func _try_craft() -> void:
	if _crafting or output.get_item(0) != null:
		return

	var ingredients := inputs.get_items_as_array()
	if ingredients.is_empty():
		return

	var recipe := CraftingSystem.find_recipe(recipes, ingredients)
	if recipe == null:
		return

	_crafting = true
	for i in range(inputs.slot_count):
		if inputs.get_item(i) != null:
			inputs.take_item(i, 1)
	output.add_item(recipe.output, 1, 0)
	_crafting = false
	crafted.emit(recipe, recipe.output)

func clear_inputs() -> void:
	for i in range(inputs.slot_count):
		if inputs.get_item(i) != null:
			inputs.take_item(i, 1)
