# crafting_session.gd — таймер + зоны готовности
class_name CraftingSession
extends RefCounted

var recipe: RecipeDef
var elapsed: float = 0.0
var _inputs_backup: Array[ItemInstance]

func _init(r: RecipeDef, inputs: Array[ItemInstance]) -> void:
	recipe = r
	_inputs_backup = inputs

func tick(dt: float) -> void: elapsed += dt

func progress() -> float:
	return clampf(elapsed / maxf(recipe.duration, 0.001), 0.0, 1.0)

# Зона готовности — для UI-гейджа: 0=сырое, 1=идеально, 2=сгорело
func doneness() -> float:
	if recipe.burn_at <= recipe.duration: return clampf(elapsed / recipe.duration, 0, 1)
	return clampf(elapsed / recipe.duration, 0, 2.0)

func is_burnt() -> bool:
	return recipe.burn_at > 0.0 and elapsed >= recipe.burn_at

func is_done() -> bool:
	# сессия «завершается» либо по duration, либо по burn_at (что раньше)
	var end_time := recipe.duration
	if recipe.burn_at > 0.0 and recipe.burn_at < end_time: end_time = recipe.burn_at
	return elapsed >= end_time

func take_result() -> Array[ItemInstance]:
	if is_burnt():
		return CraftingSystem.make_outputs(_burnt_version())
	return CraftingSystem.make_outputs(recipe)

func _burnt_version() -> RecipeDef:
	# упрощённо: переиспользуем outputs, но с state=&"burnt"
	var r := RecipeDef.new()
	r.outputs = []
	for o in recipe.outputs:
		var no := RecipeOutput.new()
		no.item_id = o.item_id
		no.count = o.count
		no.state = &"burnt"
		r.outputs.append(no)
	return r
