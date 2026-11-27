class_name Tool
extends Node2D

@export var tool_name: String = "tool";
@export var draggable: bool = true;
var equipped: bool = false;
var hovered: bool = false;

@onready var sprite: Sprite2D = $Sprite2D;
@onready var hover_area: Area2D = $Area2D;
@onready var label: Label = $Label;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	label.text = tool_name;
	
	hover_area.mouse_entered.connect(show_tip);
	hover_area.mouse_exited.connect(hide_tip);


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if equipped and draggable:
		global_position = get_global_mouse_position();
		label.visible = false;


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("equip_tool"):
		return;

	# Надеть — только при наведении.
	# Снять — в любой момент, пока надет.
	if hovered or equipped:
		equip();
		get_viewport().set_input_as_handled();


func equip() -> void:
	equipped = not equipped

	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if equipped else Input.MOUSE_MODE_VISIBLE


func show_tip():
	hovered = true;
	label.visible = true;


func hide_tip():
	hovered = false;
	label.visible = false;
