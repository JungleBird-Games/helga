class_name SlotContainerPanel
extends VBoxContainer

## Универсальное отображение любого SlotContainer: инвентаря, руки или другого контейнера.
var container: SlotContainer
var title_text: String = "Предметы"
var columns: int = 4
var allow_drop: bool = true

func configure(source: SlotContainer, title: String, grid_columns: int = 4, accepts_drop: bool = true) -> void:
	container = source
	title_text = title
	columns = maxi(1, grid_columns)
	allow_drop = accepts_drop
	if is_node_ready():
		_rebuild()

func _ready() -> void:
	_rebuild()

func _rebuild() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var title := Label.new()
	title.text = title_text
	add_child(title)
	var grid := GridContainer.new()
	grid.columns = columns
	add_child(grid)
	if container == null:
		return
	for i in range(container.slot_count):
		var slot := ItemSlotView.new()
		slot.configure(container, i, allow_drop)
		grid.add_child(slot)
