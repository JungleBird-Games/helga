class_name Customer
extends Node2D

# Ссылки на внутренние узлы префаба
@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

# Данные, которые клиент выберет
var preset: CustomerData
var final_chosen_dish: DishData

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func initialize(p_preset: CustomerData) -> void:
	self.preset = p_preset
	
	if preset.visual_skin:
		sprite.texture = preset.visual_skin
	
	var selected_order_preset = preset.roll_order()
	if selected_order_preset:
		final_chosen_dish = selected_order_preset.roll_dish()

func make_order():
	$"../OrderPanel".show_up()
	$"../OrderPanel".set_order(final_chosen_dish.name)

func give_dish(dish_name: String) -> bool:
	if dish_name == final_chosen_dish.name:
		return true
	return false
