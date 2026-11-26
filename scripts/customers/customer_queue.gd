class_name CustomerQueue
extends Node

signal customer_arrived(customer: Customer)
signal customer_finished(customer: Customer, correct: bool)
signal day_finished(day_number: int)

@export var daily_schedules: Array[DayScheduleDef] = []
@export var save_id: StringName = "main_customer_queue"

var current_day_index: int = -1
var next_customer_index: int = 0
var active_customer: Customer

func _ready() -> void:
	if has_node("/root/SaveManager"):
		SaveManager.register_customer_queue(self)

func start_day(day_index: int) -> void:
	if day_index < 0 or day_index >= daily_schedules.size():
		push_warning("CustomerQueue: нет расписания для индекса дня %d" % day_index)
		return
	if active_customer != null:
		active_customer.queue_free()
	active_customer = null
	current_day_index = day_index
	next_customer_index = 0
	_spawn_next_customer()

func start_day_number(day_number: int) -> void:
	for i in range(daily_schedules.size()):
		if daily_schedules[i] != null and daily_schedules[i].day_number == day_number:
			start_day(i)
			return
	push_warning("CustomerQueue: день %d не найден" % day_number)

func _spawn_next_customer() -> void:
	if current_day_index < 0 or current_day_index >= daily_schedules.size():
		return
	var schedule := daily_schedules[current_day_index]
	if schedule == null or next_customer_index >= schedule.customers.size():
		active_customer = null
		day_finished.emit(schedule.day_number if schedule != null else current_day_index + 1)
		return
	var definition := schedule.customers[next_customer_index]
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

func _on_customer_served(correct: bool, _item: ItemDef, _attitude: int) -> void:
	if active_customer == null:
		return
	var finished := active_customer
	customer_finished.emit(finished, correct)
	active_customer = null
	finished.queue_free()
	_spawn_next_customer.call_deferred()

func save_state() -> Dictionary:
	return {
		"current_day_index": current_day_index,
		"next_customer_index": next_customer_index,
		"active_customer": active_customer.save_state() if active_customer != null else null
	}

func load_state(data: Dictionary) -> void:
	if active_customer != null:
		active_customer.queue_free()
	active_customer = null
	current_day_index = int(data.get("current_day_index", -1))
	next_customer_index = int(data.get("next_customer_index", 0))
	var active_data = data.get("active_customer", null)
	if typeof(active_data) != TYPE_DICTIONARY:
		if current_day_index >= 0 and current_day_index < daily_schedules.size():
			var schedule := daily_schedules[current_day_index]
			if schedule != null and next_customer_index < schedule.customers.size():
				_spawn_next_customer.call_deferred()
		return
	var def_path := str(active_data.get("customer_def_path", ""))
	var item_path := str(active_data.get("requested_item_path", ""))
	var definition := load(def_path) as CustomerDef if not def_path.is_empty() else null
	var requested := load(item_path) as ItemDef if not item_path.is_empty() else null
	if definition == null:
		return
	active_customer = Customer.new()
	active_customer.name = "RestoredCustomer"
	active_customer.setup_visit(definition, requested, int(active_data.get("attitude", definition.starting_attitude)))
	active_customer.is_served = bool(active_data.get("is_served", false))
	add_child(active_customer)
	active_customer.served.connect(_on_customer_served)
	customer_arrived.emit(active_customer)
