extends Control


## Необязательная тестовая сцена. В основной игре собери экраны из отдельных объектов.
@export var station_recipes: Array[RecipeDef] = []
@export var starting_items: Array[ItemDef] = []
@export var customer_type: CustomerDef
@export_range(1, 12, 1) var station_input_count: int = 3

var station: CraftingStation
var customer: Customer
var money_label: Label

func _ready() -> void:
	for item in starting_items:
		if item != null:
			Game.inventory.add_item(item, 1)

	station = CraftingStation.new()
	station.name = "DemoStation"
	station.input_slot_count = station_input_count
	station.recipes = station_recipes
	add_child(station)

	customer = Customer.new()
	customer.name = "DemoCustomer"
	customer.customer_def = customer_type
	add_child(customer)

	_build_ui()
	Game.money_changed.connect(_update_money)
	_update_money(Game.money)

func _build_ui() -> void:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(scroll)
	var root := VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 12)
	scroll.add_child(root)

	var heading := Label.new()
	heading.text = "Тест кухни / крафтинга"
	heading.add_theme_font_size_override("font_size", 24)
	root.add_child(heading)
	money_label = Label.new()
	root.add_child(money_label)

	var inventory_view := SlotContainerPanel.new()
	inventory_view.configure(Game.inventory, "Глобальный инвентарь (ЛКМ — стопка, ПКМ — один предмет)", 4)
	root.add_child(inventory_view)
	var hand_view := SlotContainerPanel.new()
	hand_view.configure(Game.hand, "Рука", 3)
	root.add_child(hand_view)

	var station_view := CraftingStationPanel.new()
	station_view.configure(station)
	root.add_child(station_view)

	var customer_target := CustomerDropTarget.new()
	customer_target.configure(customer)
	root.add_child(customer_target)

func _update_money(value: int) -> void:
	if money_label != null:
		money_label.text = "Деньги: %d" % value
