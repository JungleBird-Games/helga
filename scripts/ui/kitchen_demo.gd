extends Control

## Назначь здесь RecipeDef-ресурсы станции и предмет, который хочет клиент.
@export var station_recipes: Array[RecipeDef] = []
@export var starting_items: Array[ItemDef] = []
@export var customer_order: ItemDef
@export_range(1, 12, 1) var station_input_count: int = 3

var station: CraftingStation
var customer: Customer
var stats_label: Label

func _ready() -> void:
	for item in starting_items:
		if item != null:
			Game.inventory.add_item(item, 1)

	station = CraftingStation.new()
	station.name = "CraftingStation"
	station.input_slot_count = station_input_count
	station.recipes = station_recipes
	add_child(station)

	customer = Customer.new()
	customer.name = "Customer"
	customer.requested_item = customer_order
	add_child(customer)

	_build_interface()
	Game.economy_changed.connect(_update_stats)
	_update_stats(Game.money, Game.reputation)

func _build_interface() -> void:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(scroll)

	var root := VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 14)
	scroll.add_child(root)

	var title := Label.new()
	title.text = "Kitchen prototype"
	title.add_theme_font_size_override("font_size", 26)
	root.add_child(title)

	stats_label = Label.new()
	root.add_child(stats_label)

	_add_section_title(root, "Глобальный инвентарь")
	var inventory_grid := GridContainer.new()
	inventory_grid.columns = 4
	root.add_child(inventory_grid)
	for i in range(Game.inventory.slot_count):
		inventory_grid.add_child(_make_slot(Game.inventory, i))

	_add_section_title(root, "Рука — 3 слота")
	var hand_row := HBoxContainer.new()
	root.add_child(hand_row)
	for i in range(Game.hand.slot_count):
		hand_row.add_child(_make_slot(Game.hand, i))

	_add_section_title(root, "Станция приготовления")
	var station_row := HBoxContainer.new()
	root.add_child(station_row)
	for i in range(station.inputs.slot_count):
		station_row.add_child(_make_slot(station.inputs, i))
	var arrow := Label.new()
	arrow.text = "→"
	arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	station_row.add_child(arrow)
	station_row.add_child(_make_slot(station.output, 0, false))

	_add_section_title(root, "Клиент")
	var customer_target := CustomerDropTarget.new()
	customer_target.configure(customer)
	root.add_child(customer_target)

	var hint := Label.new()
	hint.text = "Перетаскивай предметы мышью между слотами. На клиенте неправильное блюдо тоже исчезает."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(hint)

func _make_slot(source: SlotContainer, index: int, accepts_drop: bool = true) -> ItemSlotView:
	var view := ItemSlotView.new()
	view.configure(source, index, accepts_drop)
	return view

func _add_section_title(parent: VBoxContainer, text_value: String) -> void:
	var label := Label.new()
	label.text = text_value
	label.add_theme_font_size_override("font_size", 18)
	parent.add_child(label)

func _update_stats(current_money: int, current_reputation: int) -> void:
	if stats_label != null:
		stats_label.text = "Деньги: %d    Репутация: %d / 100" % [current_money, current_reputation]
