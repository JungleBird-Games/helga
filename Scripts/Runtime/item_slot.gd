class_name ItemSlot
extends Control

var inventory: Inventory
var index: int = -1
var single_unit_on_receive: bool = false

var _bg: Panel
var _layer_container: Control
var _count_label: Label

func _ready() -> void:
	custom_minimum_size = Vector2(72, 72)

	_bg = Panel.new()
	_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg)

	_layer_container = Control.new()
	_layer_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_layer_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_layer_container)

	_count_label = Label.new()
	_count_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_count_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_count_label.add_theme_constant_override("outline_size", 4)
	_count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_count_label)

func render(item: ItemInstance) -> void:
	for c in _layer_container.get_children():
		c.queue_free()
	if item == null:
		_count_label.text = ""
		tooltip_text = ""
		return

	var layers: Array = item.def.get_layers_for(item.state)
	for tex in layers:
		var tr := TextureRect.new()
		tr.texture = tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_layer_container.add_child(tr)

	_count_label.text = str(item.count) if item.count > 1 else ""
	tooltip_text = item.def.display_name

# ---------- drag & drop ----------
func _get_drag_data(_pos: Vector2) -> Variant:
	if inventory == null: return null
	var item := inventory.get_slot(index)
	if item == null: return null

	var preview := Control.new()
	preview.custom_minimum_size = Vector2(56, 56)
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for tex in item.def.get_layers_for(item.state):
		var tr := TextureRect.new()
		tr.texture = tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tr.modulate.a = 0.75
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		preview.add_child(tr)

	if item.count > 1:
		var lbl := Label.new()
		lbl.text = str(item.count)
		lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		lbl.add_theme_constant_override("outline_size", 4)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		preview.add_child(lbl)

	set_drag_preview(preview)
	return {"inventory": inventory, "index": index}

func _can_drop_data(_pos: Vector2, data: Variant) -> bool:
	if not data is Dictionary: return false
	var src_inv: Inventory = data.get("inventory")
	if src_inv == null: return false
	if src_inv == inventory and data.get("index") == index: return false
	var item: ItemInstance = src_inv.get_slot(int(data.get("index")))
	if item == null: return false
	if not inventory.accepts(item): return false

	if single_unit_on_receive:
		var dst_item := inventory.get_slot(index)
		if dst_item != null and not dst_item.can_merge_with(item):
			return false

	return true

func _drop_data(_pos: Vector2, data: Variant) -> void:
	if not _can_drop_data(Vector2.ZERO, data): return
	var src_inv: Inventory = data["inventory"]
	var src_idx: int = int(data["index"])
	var src_item := src_inv.get_slot(src_idx)
	if src_item == null: return
	var dst_item := inventory.get_slot(index)

	if single_unit_on_receive:
		_receive_one(src_inv, src_idx, dst_item)
	else:
		_receive_full(src_inv, src_idx, src_item, dst_item)

func _receive_one(src_inv: Inventory, src_idx: int, dst_item: ItemInstance) -> void:
	var taken := src_inv.remove_at(src_idx, 1)
	if taken == null: return
	if dst_item != null:
		dst_item.count += taken.count
		inventory.slot_changed.emit(index)
	else:
		inventory.place_at(index, taken)

func _receive_full(src_inv: Inventory, src_idx: int, src_item: ItemInstance, dst_item: ItemInstance) -> void:
	if dst_item == null:
		var moved := src_inv.remove_at(src_idx)
		inventory.place_at(index, moved)
	elif dst_item.can_merge_with(src_item):
		var add_count := src_item.count
		dst_item.count += add_count
		src_inv.remove_at(src_idx)
		inventory.slot_changed.emit(index)
	else:
		inventory.swap_slots(src_inv, index, src_idx)
