class_name CustomerDropTarget
extends PanelContainer

var customer: Customer
var message_label: Label

func configure(value: Customer) -> void:
	customer = value

func _ready() -> void:
	custom_minimum_size = Vector2(260, 110)
	message_label = Label.new()
	message_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(message_label)
	refresh()
	if customer != null:
		customer.served.connect(_on_customer_served)

func refresh() -> void:
	if not is_node_ready():
		return
	if customer == null or customer.requested_item == null:
		message_label.text = "Клиент не настроен"
	elif customer.is_served:
		message_label.text = "Клиент обслужен"
	else:
		message_label.text = "Заказ: %s\nПеретащи блюдо сюда" % customer.requested_item.display_name

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if customer == null or customer.is_served or typeof(data) != TYPE_DICTIONARY:
		return false
	if not data.has("source") or not data.has("index"):
		return false
	var source: SlotContainer = data["source"]
	return source != null and source.get_item(int(data["index"])) != null

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	var source: SlotContainer = data["source"]
	var index: int = int(data["index"])
	var item := source.get_item(index)
	if customer.receive_item(item):
		source.take_item(index, 1)

func _on_customer_served(correct: bool, _item: ItemDef) -> void:
	message_label.text = "Заказ выполнен!" if correct else "Неверное блюдо! Репутация снижена."
