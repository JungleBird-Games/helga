extends Node

## Простое сохранение в user://savegame.json. Ресурсы предметов должны быть .tres/.res файлами.
const SAVE_PATH := "user://savegame.json"

var _stations: Dictionary = {}
var _queues: Dictionary = {}

func register_station(station) -> void:
	if station == null or station.save_id == &"":
		return
	_stations[station.save_id] = station

func register_customer_queue(queue) -> void:
	if queue == null or queue.save_id == &"":
		return
	_queues[queue.save_id] = queue

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func save_game() -> bool:
	var station_data: Dictionary = {}
	for key in _stations:
		var station: CraftingStation = _stations[key]
		if is_instance_valid(station):
			station_data[String(key)] = station.save_state()
	var queue_data: Dictionary = {}
	for key in _queues:
		var queue: CustomerQueue = _queues[key]
		if is_instance_valid(queue):
			queue_data[String(key)] = queue.save_state()
	var data := {
		"version": 2,
		"game": Game.save_state(),
		"stations": station_data,
		"customer_queues": queue_data
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("SaveManager: не удалось открыть файл сохранения для записи")
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return true

func load_game() -> bool:
	if not has_save():
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_error("SaveManager: не удалось открыть файл сохранения")
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("SaveManager: файл сохранения повреждён или имеет неверный формат")
		return false
	var data: Dictionary = parsed
	if int(data.get("version", 0)) != 2:
		push_error("SaveManager: неподдерживаемая версия сохранения")
		return false
	Game.load_state(data.get("game", {}))
	var station_data: Dictionary = data.get("stations", {})
	for key in station_data:
		if _stations.has(StringName(key)) and is_instance_valid(_stations[StringName(key)]):
			_stations[StringName(key)].load_state(station_data[key])
	var queue_data: Dictionary = data.get("customer_queues", {})
	for key in queue_data:
		if _queues.has(StringName(key)) and is_instance_valid(_queues[StringName(key)]):
			_queues[StringName(key)].load_state(queue_data[key])
	return true

func delete_save() -> bool:
	if not has_save():
		return true
	var error := DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	if error != OK:
		push_error("SaveManager: не удалось удалить сохранение, код ошибки: %d" % error)
		return false
	return true
