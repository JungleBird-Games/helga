class_name CraftingStationPanel
extends PanelContainer

## Оконный UI станции. Сам объект CraftingStation живёт отдельно и сохраняет содержимое при закрытии окна.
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
	var root := VBoxContainer.new()
	add_child(root)
	var title := Label.new()
	title.text = "Станция приготовления"
	root.add_child(title)

	if station == null or station.inputs == null or station.output == null:
		var warning := Label.new()
		warning.text = "Сначала назначь существующий объект CraftingStation через configure()."
		root.add_child(warning)
		return

	var inputs_title := Label.new()
	inputs_title.text = "Ингредиенты"
	root.add_child(inputs_title)
	var inputs_row := HBoxContainer.new()
	root.add_child(inputs_row)
	for i in range(station.inputs.slot_count):
		var slot := ItemSlotView.new()
		slot.configure(station.inputs, i)
		inputs_row.add_child(slot)

	var output_title := Label.new()
	output_title.text = "Готовый предмет (забери, чтобы завершить крафт)"
	root.add_child(output_title)
	var output_slot := ItemSlotView.new()
	output_slot.configure(station.output, 0, false)
	root.add_child(output_slot)
