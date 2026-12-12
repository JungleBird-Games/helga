class_name CustomerQueue
extends Node

signal customer_arrived(customer: Customer)
signal customer_finished(customer: Customer, correct: bool)
signal day_finished(day_number: int)

@export var levels: Array[CustomerLevelDef] = []
@export_range(1, 100, 1) var daily_customer_count: int = 10
@export var save_id: StringName = "main_customer_queue"

var current_day_number: int = 0
var current_level: int = 0
var generated_queue: Array[CustomerDef] = []
var next_customer_index: int = 0
var active_customer: Customer


func _ready() -> void:
	if has_node("/root/SaveManager"):
		SaveManager.register_customer_queue(self)


func get_level_by_reputation(value: int = -1) -> int:
	var reputation := Game.reputation if value < 0 else value
	var result := 0
	for level_def in levels:
		if level_def != null and level_def.required_reputation <= reputation:
			result = maxi(result, level_def.level)
	return clampi(result, 0, 6)


func start_day(day_number: int) -> void:
	if active_customer != null:
		active_customer.queue_free()
	active_customer = null
	current_day_number = day_number
	current_level = get_level_by_reputation()
	next_customer_index = 0
	generated_queue.clear()
	
	# Вычисление количества посетителей в очереди
	daily_customer_count = randi_range(levels[current_level-1].customer_number_range.x, levels[current_level-1].customer_number_range.y)

	var available_customers: Array[CustomerDef] = []
	for level_def in levels:
		if level_def == null or level_def.level > current_level:
			continue
		for definition in level_def.added_customers:
			if definition != null:
				available_customers.append(definition)

	if available_customers.is_empty():
		push_warning("CustomerQueue: для уровня %d не настроены клиенты" % current_level)
		day_finished.emit(current_day_number)
		return

	# Выбор с возвращением: один тип клиента может встретиться несколько раз за день.
	for _i in range(daily_customer_count):
		generated_queue.append(available_customers.pick_random())
	_spawn_next_customer()


func start_day_number(day_number: int) -> void:
	start_day(day_number)


func _spawn_next_customer() -> void:
	if next_customer_index >= generated_queue.size():
		active_customer = null
		day_finished.emit(current_day_number)
		return
	var definition := generated_queue[next_customer_index]
	next_customer_index += 1
	if definition == null:
		_spawn_next_customer()
		return
	active_customer = Customer.new()
	active_customer.name = "Customer_%s_%d" % [String(definition.id), next_customer_index]
	active_customer.setup_visit(definition)
	add_child(active_customer)
	active_customer.served.connect(_on_customer_served)
	customer_arrived.emit(active_customer)


func _on_customer_served(correct: bool, _item: ItemDef) -> void:
	if active_customer == null:
		return
	var finished := active_customer
	customer_finished.emit(finished, correct)
	active_customer = null
	finished.queue_free()
	_spawn_next_customer.call_deferred()


func save_state() -> Dictionary:
	var queue_paths: Array[String] = []
	for definition in generated_queue:
		queue_paths.append(definition.resource_path if definition != null else "")
	return {
		"current_day_number": current_day_number,
		"current_level": current_level,
		"generated_queue": queue_paths,
		"next_customer_index": next_customer_index,
		"active_customer": active_customer.save_state() if active_customer != null else null
	}


func load_state(data: Dictionary) -> void:
	if active_customer != null:
		active_customer.queue_free()
	active_customer = null
	current_day_number = int(data.get("current_day_number", 0))
	current_level = clampi(int(data.get("current_level", 0)), 0, 6)
	next_customer_index = int(data.get("next_customer_index", 0))
	generated_queue.clear()
	for path_value in data.get("generated_queue", []):
		var path := str(path_value)
		var definition := load(path) as CustomerDef if not path.is_empty() else null
		if definition != null:
			generated_queue.append(definition)

	var active_data = data.get("active_customer", null)
	if typeof(active_data) == TYPE_DICTIONARY:
		var def_path := str(active_data.get("customer_def_path", ""))
		var item_path := str(active_data.get("requested_item_path", ""))
		var definition := load(def_path) as CustomerDef if not def_path.is_empty() else null
		var requested := load(item_path) as ItemDef if not item_path.is_empty() else null
		if definition != null:
			active_customer = Customer.new()
			active_customer.name = "RestoredCustomer"
			active_customer.setup_visit(definition, requested)
			active_customer.is_served = bool(active_data.get("is_served", false))
			add_child(active_customer)
			active_customer.served.connect(_on_customer_served)
			customer_arrived.emit(active_customer)
	elif next_customer_index < generated_queue.size():
		_spawn_next_customer.call_deferred()
