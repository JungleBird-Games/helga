class_name CustomerDropTarget
extends PanelContainer

var customer: Customer
var message_label: Label
var _connected_customer: Customer

func configure(value: Customer) -> void:
	if _connected_customer != null and _connected_customer.served.is_connected(_on_customer_served):
		_connected_customer.served.disconnect(_on_customer_served)
	customer = value
	if is_node_ready():
		_bind_customer()
		refresh()

func _ready() -> void:
	custom_minimum_size = Vector2(260, 110)
	message_label = Label.new()
	message_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(message_label)
	_bind_customer()
	refresh()

func _bind_customer() -> void:
	if customer == null:
		return
	if not customer.served.is_connected(_on_customer_served):
		customer.served.connect(_on_customer_served)
	_connected_customer = customer

func refresh() -> void:
	if not is_node_ready():
		return
	if customer == null or customer.customer_def == null or customer.customer_def.requested_item == null:
		message_label.text = "Клиент не настроен"
	elif customer.is_served:
		message_label.text = "Клиент обслужен"
	else:
		message_label.text = "%s хочет: %s\nПеретащи предмет сюда" % [customer.customer_def.display_name, customer.customer_def.requested_item.display_name]

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if customer == null or customer.is_served or typeof(data) != TYPE_DICTIONARY:
		return false
	if not data.has("source") or not data.has("index"):
		return false
	var source: SlotContainer = data["source"]
	return source != null and source.get_item(int(data["index"])) != null and not source.locked

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	var source: SlotContainer = data["source"]
	var index := int(data["index"])
	var item := source.get_item(index)
	if item != null and customer.receive_item(item):
		source.take_item(index, 1)

func _on_customer_served(correct: bool, _item: ItemDef, attitude: int) -> void:
	message_label.text = ("Верный заказ!" if correct else "Неверное блюдо!") + "\nОтношение клиента: %d/100" % attitude
