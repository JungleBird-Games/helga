# crafting_station.gd
class_name CraftingStation
extends Node2D

signal contents_changed
signal session_started(session: CraftingSession)
signal session_progress(session: CraftingSession)
signal session_finished(recipe: RecipeDef, outputs: Array[ItemInstance])

@export var station_type: StringName

var _contents: Array[ItemInstance] = []
var _session: CraftingSession = null

func add_item(item: ItemInstance) -> void:
	_contents.append(item)
	contents_changed.emit()

func remove_item(index: int) -> ItemInstance:
	var it := _contents[index]
	_contents.remove_at(index)
	contents_changed.emit()
	return it

func try_craft() -> bool:
	if _session != null: return false
	var recipe := CraftingSystem.resolve(_contents, station_type)
	if recipe == null:
		CraftingSystem.craft_failed.emit("no_recipe")
		return false

	if recipe.duration <= 0.0:
		_finish(recipe)
	else:
		_session = CraftingSession.new(recipe, _contents.duplicate())
		_contents.clear()
		contents_changed.emit()
		session_started.emit(_session)
	return true

func _process(dt: float) -> void:
	if _session == null: return
	_session.tick(dt)
	session_progress.emit(_session)
	if _session.is_done():
		var r := _session.recipe
		var outs := _session.take_result()
		_session = null
		session_finished.emit(r, outs)

func _finish(recipe: RecipeDef) -> void:
	_contents.clear()
	contents_changed.emit()
	var outs := CraftingSystem.make_outputs(recipe)
	session_finished.emit(recipe, outs)
