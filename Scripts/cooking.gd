class_name Cooking
extends Node2D


@export var starting_items: Array[ItemDef] = []

@onready var cutting_board: CraftingStation = $Stations/CuttingBoard
@onready var cutting_board_view: CraftingStationPanel = $StationScreens/CuttingBoardScreen/CraftingStationPanel
@onready var cutting_board_screen: CanvasLayer = $StationScreens/CuttingBoardScreen



func _ready() -> void:
	# Настройка разделочной доски
	cutting_board.name = "Разделочная доска"
	cutting_board.input_slot_count = 3
	cutting_board_view.configure(cutting_board)
	(cutting_board_screen.get_node("CloseButton") as Button).pressed.connect(
		func(): _hide_screen(cutting_board_screen)
	)
	$CuttingBoardButton.pressed.connect(
		func(): _show_screen(cutting_board_screen)
	)
	
	# Настройка инвентаря
	for item in starting_items:
		if item != null:
			Game.inventory.add_item(item, 1)
	var inventory_panel = $StationScreens/InventoryScreen/InventoryPanel
	inventory_panel.configure(
		Game.inventory,
		"Инвентарь",
		5
	)
	$StationScreens/InventoryScreen/CloseButton.pressed.connect(
		func(): _hide_screen($StationScreens/InventoryScreen)
	)
	$InventoryButton.pressed.connect(
		func(): _show_screen($StationScreens/InventoryScreen)
	)


func _show_screen(screen: CanvasLayer):
	screen.show()


func _hide_screen(screen: CanvasLayer):
	screen.hide()
