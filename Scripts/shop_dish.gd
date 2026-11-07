class_name ShopDish
extends Node2D


@export var preset: DishData
@onready var sprite: Sprite2D = $Sprite2D
@onready var hover_area = $Area2D
@onready var tip_label = $TipLabel
var dish_name: String

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if preset: initialize()
	
	

# Called when the node enters the scene tree for the first time.
func initialize() -> void:
	if preset.texture:
		sprite.texture = preset.texture
	dish_name = preset.name
	tip_label.text = dish_name
	
	hover_area.mouse_entered.connect(show_tip)
	hover_area.mouse_exited.connect(hide_tip)
	hover_area.input_event.connect(
		func (viewport: Node, event: InputEvent, shape_idx: int):
			on_dish_clicked(viewport, event, shape_idx)
	)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func show_tip():
	tip_label.visible = true

func hide_tip():
	tip_label.visible = false

func on_dish_clicked(viewport: Node, event: InputEvent, shape_idx: int):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		$"/root/Level/Shop".propose_dish(dish_name)
