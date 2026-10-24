class_name Cooking
extends Node2D

@export var dish_prefab: PackedScene
@export var filleted_cod_data: DishData
@export var filleted_herring_data : DishData
@export var dried_herring_data : DishData

#@onready var cutting_board: Sprite2D = $Sprite2D
#@onready var countertop: Sprite2D = $Sprite2D2

var current_fish: Fish

@onready var board: Sprite2D = $Board
@onready var table: Sprite2D = $Table

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func put_fish_on_board(fish_to_put: Fish) -> void:
	if current_fish:
		current_fish.reparent(table)
	
	current_fish = fish_to_put
	current_fish.reparent(board)
	current_fish.position = Vector2(0, 165)
	current_fish.rotation_degrees = 77.0

	_update_table()

func fillet_current_fish() -> void:
	current_fish.queue_free()
	var new_dish: ShopDish
	new_dish = dish_prefab.instantiate() as ShopDish
	board.add_child(new_dish)
	#if current_fish.name == "Cod":
	new_dish.preset = filleted_cod_data
	new_dish.initialize()
	new_dish.position = Vector2(0, 165)
	new_dish.rotation_degrees = 77

func _update_table():
	var i = 0
	for fish in table.get_children():
	#for fish: Fish in fishes_on_board:
		fish.position.x = 0.0
		fish.position.y = -85 + 150 * i 
		fish.rotation_degrees = 0
		i += 1
