class_name CraftingStation
extends Node

signal crafted(recipe: RecipeDef, result: ItemDef)

## save_id относится к экземпляру станции в мире, а не к общему ресурсу типа станции.
@export var save_id: StringName = "station"
@export var station_def: CraftingStationDef

var display_name: String:
	get:
		return station_def.display_name if station_def != null else "Станция приготовления"

var input_slot_count: int:
	get:
		return station_def.input_slot_count if station_def != null else 3

var recipes: Array[RecipeDef]:
	get:
		return station_def.recipes if station_def != null else []

var inputs: SlotContainer
var output: SlotContainer
var pending_recipe: RecipeDef
var _internal_output_change: bool = false
var _consuming_inputs: bool = false

func _ready() -> void:
	if station_def == null:
		push_error("CraftingStation '%s': не назначен CraftingStationDef." % name)
		return

	inputs = SlotContainer.new()
	inputs.name = "Inputs"
	add_child(inputs)
	inputs.setup(input_slot_count, 1)
	inputs.changed.connect(_refresh_recipe)

	output = SlotContainer.new()
	output.name = "Output"
	add_child(output)
	output.setup(1, 1)
	output.changed.connect(_on_output_changed)

	_refresh_recipe()
	if has_node("/root/SaveManager"):
		SaveManager.register_station(self)

## Результат — только предварительный. Ингредиенты остаются доступными для изменения.
func _refresh_recipe() -> void:
	if _consuming_inputs or inputs == null or output == null:
		return
	var recipe := CraftingSystem.find_recipe(recipes, inputs.get_items_as_array())
	pending_recipe = recipe
	_internal_output_change = true
	if recipe == null:
		output.clear_slot(0)
	else:
		if output.get_item(0) == null or output.get_item(0).id != recipe.output.id:
			output.clear_slot(0)
			output.add_item(recipe.output, 1, 0)
	_internal_output_change = false
	if recipe != null:
		crafted.emit(recipe, recipe.output)

## Игрок забрал результат из output: только теперь расходуем ингредиенты.
func _on_output_changed() -> void:
	if _internal_output_change or _consuming_inputs:
		return
	if output.get_item(0) != null or pending_recipe == null:
		return
	_consume_inputs()

func _consume_inputs() -> void:
	_consuming_inputs = true
	pending_recipe = null
	for i in range(inputs.slot_count):
		inputs.clear_slot(i)
	_consuming_inputs = false
	_refresh_recipe()

func has_ready_output() -> bool:
	return output != null and output.get_item(0) != null

func save_state() -> Dictionary:
	return {"inputs": inputs.serialize_slots() if inputs != null else []}

func load_state(data: Dictionary) -> void:
	if inputs != null:
		inputs.restore_slots(data.get("inputs", []))
		_refresh_recipe()
