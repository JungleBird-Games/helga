class_name CraftingStationPanel
extends PanelContainer

## Это только окно. Сам объект CraftingStation существует независимо от UI.
var station: CraftingStation

func configure(value: CraftingStation) -> void:
	station = value
	if is_node_ready():
		_rebuild()

func _ready() -> void:
	_rebuild()

func _rebuild() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	add_child(margin)

	var root := VBoxContainer.new()
	margin.add_child(root)

	var title := Label.new()
	title.text = "Станция приготовления"
	title.add_theme_font_size_override("font_size", 24)
	root.add_child(title)

	if station == null or station.inputs == null or station.output == null:
		var warning := Label.new()
		warning.text = "Не назначена станция через configure()."
		root.add_child(warning)
		return
	var inputs_title := Label.new()
	inputs_title.text = "Ингредиенты"
	root.add_child(inputs_title)
	var inputs_row := HBoxContainer.new()
	root.add_child(inputs_row)
	for i in range(station.inputs.slot_count):
		var slot := ItemSlotView.new()
		slot.configure(station.inputs, i, true)
		inputs_row.add_child(slot)
	var output_title := Label.new()
	output_title.text = "Результат"
	root.add_child(output_title)
	var output_slot := ItemSlotView.new()
	output_slot.configure(station.output, 0, false)
	root.add_child(output_slot)
