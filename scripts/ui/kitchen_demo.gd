extends Control

## Тестовая сцена для инвентаря, крафтинга и очереди клиентов.
## Стартовые предметы, уровни клиентов и длина очереди назначаются через Inspector.
@export var station_recipes: Array[RecipeDef] = []
@export var starting_items: Array[StartingItemDef] = []
@export var customer_levels: Array[CustomerLevelDef] = []
@export_range(1, 100, 1) var daily_customer_count: int = 10
@export_range(1, 365, 1) var test_day_number: int = 1
@export_range(1, 12, 1) var station_input_count: int = 3

var station: CraftingStation
var customer_queue: CustomerQueue
var money_label: Label
var reputation_label: Label
var queue_status_label: Label
var customer_status_label: Label
var customer_target: CustomerDropTarget

func _ready() -> void:
	_add_starting_items()
	_create_station()
	_create_customer_queue()
	_build_ui()

	if not Game.money_changed.is_connected(_update_money):
		Game.money_changed.connect(_update_money)
	if not Game.reputation_changed.is_connected(_update_reputation):
		Game.reputation_changed.connect(_update_reputation)
	_update_money(Game.money)
	_update_reputation(Game.reputation)

func _add_starting_items() -> void:
	for entry in starting_items:
		if entry == null or entry.item == null:
			continue
		var remaining := Game.inventory.add_item(entry.item, entry.amount)
		if remaining > 0:
			push_warning("Не удалось поместить %d предметов %s в тестовый инвентарь" % [remaining, entry.item.display_name])

func _create_station() -> void:
	station = CraftingStation.new()
	station.name = "DemoStation"
	station.save_id = &"demo_station"
	station.input_slot_count = station_input_count
	station.recipes = station_recipes
	add_child(station)

func _create_customer_queue() -> void:
	customer_queue = CustomerQueue.new()
	customer_queue.name = "DemoCustomerQueue"
	customer_queue.save_id = &"demo_customer_queue"
	customer_queue.levels = customer_levels
	customer_queue.daily_customer_count = daily_customer_count
	customer_queue.customer_arrived.connect(_on_customer_arrived)
	customer_queue.customer_finished.connect(_on_customer_finished)
	customer_queue.day_finished.connect(_on_day_finished)
	add_child(customer_queue)

func _build_ui() -> void:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(scroll)

	var root := VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 12)
	scroll.add_child(root)

	var heading := Label.new()
	heading.text = "Тест кухни / крафтинга / очереди клиентов"
	heading.add_theme_font_size_override("font_size", 24)
	root.add_child(heading)

	money_label = Label.new()
	root.add_child(money_label)
	reputation_label = Label.new()
	root.add_child(reputation_label)
	_update_reputation(Game.reputation)

	var save_row := HBoxContainer.new()
	root.add_child(save_row)
	_add_action_button(save_row, "Сохранить", func(): SaveManager.save_game())
	_add_action_button(save_row, "Загрузить", func():
		if SaveManager.load_game():
			_update_queue_status("Состояние загружено")
	)
	_add_action_button(save_row, "Удалить сохранение", func(): SaveManager.delete_save())

	var queue_box := VBoxContainer.new()
	root.add_child(queue_box)
	var queue_heading := Label.new()
	queue_heading.text = "Очередь клиентов"
	queue_heading.add_theme_font_size_override("font_size", 20)
	queue_box.add_child(queue_heading)
	queue_status_label = Label.new()
	queue_box.add_child(queue_status_label)
	customer_status_label = Label.new()
	queue_box.add_child(customer_status_label)
	var queue_buttons := HBoxContainer.new()
	queue_box.add_child(queue_buttons)
	_add_action_button(queue_buttons, "Начать / перезапустить день", func():
		customer_target.configure(null)
		customer_queue.start_day(test_day_number)
	)
	_update_queue_status("Назначь расписание в Inspector и нажми «Начать день»")

	var inventory_view := SlotContainerPanel.new()
	inventory_view.configure(Game.inventory, "Инвентарь (ЛКМ / ПКМ)", 4)
	root.add_child(inventory_view)

	var hand_view := SlotContainerPanel.new()
	hand_view.configure(Game.hand, "Рука", 3)
	root.add_child(hand_view)

	var station_view := CraftingStationPanel.new()
	station_view.configure(station)
	root.add_child(station_view)

	customer_target = CustomerDropTarget.new()
	customer_target.configure(null)
	root.add_child(customer_target)

func _add_action_button(parent: HBoxContainer, text_value: String, action: Callable) -> void:
	var button := Button.new()
	button.text = text_value
	button.pressed.connect(action)
	parent.add_child(button)

func _on_customer_arrived(customer: Customer) -> void:
	customer_target.configure(customer)
	var customer_name := customer.customer_def.display_name if customer.customer_def != null else "Клиент"
	var order_name := customer.requested_item.display_name if customer.requested_item != null else "не задан"
	customer_status_label.text = "Сейчас обслуживается: %s — заказ: %s" % [customer_name, order_name]
	_update_queue_status("День %d · следующий клиент №%d" % [test_day_number, customer_queue.next_customer_index])

func _on_customer_finished(customer: Customer, correct: bool) -> void:
	var customer_name := customer.customer_def.display_name if customer.customer_def != null else "Клиент"
	var result := "заказ выполнен верно" if correct else "выдано неправильное блюдо"
	customer_status_label.text = "%s: %s" % [customer_name, result]
	customer_target.configure(null)

func _on_day_finished(day_number: int) -> void:
	_update_queue_status("День %d завершён — все клиенты обслужены" % day_number)
	customer_target.configure(null)

func _update_queue_status(value: String) -> void:
	if queue_status_label != null:
		queue_status_label.text = value

func _update_money(value: int) -> void:
	if money_label != null:
		money_label.text = "Деньги: %d" % value

func _update_reputation(value: int) -> void:
	if reputation_label != null:
		reputation_label.text = "Репутация: %d/1000 · уровень %d" % [value, customer_queue.get_level_by_reputation(value)]
