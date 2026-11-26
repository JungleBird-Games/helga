class_name CustomerDropTarget
extends PanelContainer

var customer: Customer
var message_label: Label
var _connected_customer: Customer

func configure(value: Customer) -> void:
	if is_instance_valid(_connected_customer) and _connected_customer.served.is_connected(_on_customer_served):
		_connected_customer.served.disconnect(_on_customer_served)
	customer = value
	if is_node_ready():
		_bind_customer()
		refresh()

func _ready() -> void:
	custom_minimum_size = Vector2(260, 110)
	mouse_filter = Control.MOUSE_FILTER_STOP
	message_label = Label.new()
	message_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(message_label)
	_bind_customer()
	refresh()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if customer != null and Game.cursor_stack != null:
			Game.give_cursor_item_to_customer(customer)
		accept_event()

func _bind_customer() -> void:
	if customer == null:
		return
	if not customer.served.is_connected(_on_customer_served):
		customer.served.connect(_on_customer_served)
	_connected_customer = customer

func refresh() -> void:
	if not is_node_ready():
		return
	if customer == null or customer.customer_def == null or customer.requested_item == null:
		message_label.text = "Клиент не настроен"
	elif customer.is_served:
		message_label.text = "Клиент обслужен"
	else:
		message_label.text = "%s хочет: %s\nКликни сюда, удерживая предмет на курсоре" % [customer.customer_def.display_name, customer.requested_item.display_name]

func _on_customer_served(correct: bool, _item: ItemDef, attitude: int) -> void:
	message_label.text = ("Верный заказ!" if correct else "Неверное блюдо!") + "\nОтношение клиента: %d/100" % attitude
