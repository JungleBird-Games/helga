class_name Cooking
extends Node2D


@export var starting_items: Array[StartingItemDef] = []

@onready var buttons_container: CenterContainer = $ButtonsContainer
@onready var cutting_board_button: Button = buttons_container.get_node("HBoxContainer/CuttingBoardButton")
@onready var drying_rack_button: Button = buttons_container.get_node("HBoxContainer/DryingRackButton")
@onready var inventory_button: Button = buttons_container.get_node("HBoxContainer/InventoryButton")

@onready var cutting_board: CraftingStation = $Stations/CuttingBoard
@onready var cutting_board_view: CraftingStationPanel = $StationScreens/CuttingBoardScreen/CraftingStationPanel
@onready var cutting_board_screen: CanvasLayer = $StationScreens/CuttingBoardScreen

@onready var drying_rack: CraftingStation = $Stations/DryingRack
@onready var drying_rack_screen: CanvasLayer = $StationScreens/DryingRackScreen
@onready var drying_rack_view: CraftingStationPanel = $StationScreens/DryingRackScreen/CraftingStationPanel

@onready var inventory_panel = $StationScreens/InventoryScreen/InventoryPanel
@onready var inventory_screen = $StationScreens/InventoryScreen


func _ready() -> void:
	_set_up_crafting_stations()


# Настройка станций крафтинга
func _set_up_crafting_stations() -> void:
	# Настройка разделочной доски
	cutting_board.name = "Разделочная доска"
	cutting_board.input_slot_count = 3
	cutting_board_view.configure(cutting_board)
	(cutting_board_screen.get_node("CloseButton") as Button).pressed.connect(
		func(): _hide_screen(cutting_board_screen)
	)
	cutting_board_button.pressed.connect(
		func(): _show_screen(cutting_board_screen)
	)
	
	# Настройка стойки для сушки
	drying_rack.name = "Стойка для сушки"
	drying_rack.input_slot_count = 3
	drying_rack_view.configure(drying_rack)
	(drying_rack_screen.get_node("CloseButton") as Button).pressed.connect(
		func(): _hide_screen(drying_rack_screen)
	)
	drying_rack_button.pressed.connect(
		func(): _show_screen(drying_rack_screen)
	)
	
	# Настройка инвентаря
	_add_starting_items()
	inventory_panel.configure(
		Game.inventory,
		"Инвентарь",
		10
	)
	$StationScreens/InventoryScreen/CloseButton.pressed.connect(
		func(): _hide_screen(inventory_screen)
	)
	inventory_button.pressed.connect(
		func(): _show_screen(inventory_screen)
	)


# Добавление начальных предметов в инвентарь
func _add_starting_items() -> void:
	for entry in starting_items:
		if entry == null or entry.item == null:
			continue
		var remaining := Game.inventory.add_item(entry.item, entry.amount)
		if remaining > 0:
			push_warning("Не удалось поместить %d предметов %s в тестовый инвентарь" % [remaining, entry.item.display_name])


func _show_screen(screen: CanvasLayer) -> void:
	screen.show()


func _hide_screen(screen: CanvasLayer) -> void:
	screen.hide()


func hide_all_screens() -> void:
	_hide_screen(cutting_board_screen)
	_hide_screen(drying_rack_screen)
	_hide_screen(inventory_screen)
