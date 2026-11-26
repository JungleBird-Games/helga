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
	mouse_filter = Control.MOUSE_FILTER_STOP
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
	_label.text = "%s\n×%d" % [item.display_name, container.get_amount(slot_index)]

## Sticky cursor: предмет поднимается кликом и остаётся на курсоре до следующего клика.
func _gui_input(event: InputEvent) -> void:
	if not event is InputEventMouseButton or not event.pressed:
		return
	if event.button_index == MOUSE_BUTTON_LEFT:
		if not allow_drop and Game.cursor_stack != null:
			accept_event()
			return
		Game.click_slot(container, slot_index, false)
		accept_event()
	elif event.button_index == MOUSE_BUTTON_RIGHT:
		if not allow_drop and Game.cursor_stack != null:
			accept_event()
			return
		Game.click_slot(container, slot_index, true)
		accept_event()
