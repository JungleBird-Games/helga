class_name ItemSlotView
extends PanelContainer

var container: SlotContainer
var slot_index: int = 0
var allow_drop: bool = true

var _icon: TextureRect
var _label: Label

func configure(source: SlotContainer, index: int, accepts_drop: bool = true) -> void:
	container = source
	slot_index = index
	allow_drop = accepts_drop

func _ready() -> void:
	custom_minimum_size = Vector2(92, 86)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(column)

	_icon = TextureRect.new()
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon.custom_minimum_size = Vector2(42, 42)
	_icon.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	column.add_child(_icon)

	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_label)

	if container != null:
		container.changed.connect(refresh)
	refresh()

func refresh() -> void:
	if not is_node_ready():
		return
	var item := container.get_item(slot_index) if container != null else null
	if item == null:
		_icon.texture = null
		_label.text = "Пусто"
		return
	_icon.texture = item.icon
	var amount := container.get_amount(slot_index)
	_label.text = item.display_name + (" ×%d" % amount if amount > 1 else "")

func _get_drag_data(_at_position: Vector2) -> Variant:
	if container == null:
		return null
	var item := container.get_item(slot_index)
	if item == null:
		return null
	var preview := Label.new()
	preview.text = item.display_name
	set_drag_preview(preview)
	return {"source": container, "index": slot_index}

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if not allow_drop or container == null or typeof(data) != TYPE_DICTIONARY:
		return false
	if not data.has("source") or not data.has("index"):
		return false
	var source: SlotContainer = data["source"]
	if source == null or source == container:
		return false
	var item: ItemDef = source.get_item(int(data["index"]))
	return item != null and container.can_receive(item, source.get_amount(int(data["index"])), slot_index)

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	var source: SlotContainer = data["source"]
	source.transfer_to(int(data["index"]), container, slot_index)
