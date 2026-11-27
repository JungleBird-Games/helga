class_name Knife
extends Tool

var lmb_hold: bool = false;
var rmb_hold: bool = false;


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super();
	hover_area.input_event.connect(_on_hover_area_input_event);


func _process(_delta: float) -> void:
	super(_delta);
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_end_lmb_hold();
		return;



func _on_hover_area_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_start_lmb_hold();


func _start_lmb_hold() -> void:
	if lmb_hold:
		return;

	lmb_hold = true;
	slice();


func _end_lmb_hold() -> void:
	if not lmb_hold:
		return;

	lmb_hold = false;
	sprite.skew = 0;


func slice():
	if equipped and lmb_hold:
		sprite.skew = -0.45;
