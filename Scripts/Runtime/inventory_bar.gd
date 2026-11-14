class_name InventoryBar
extends GridContainer

var inventory_ref: Inventory
@export var slot_count: int = 24
@export var single_unit_on_receive: bool = false
@export var columns_count: int = 8

var _slots: Array[ItemSlot] = []

func _ready() -> void:
	call_deferred("_initial_setup")

func _initial_setup() -> void:
	if inventory_ref == null:
		inventory_ref = PlayerInventory.inventory
	rebuild()

func rebuild() -> void:
	if inventory_ref == null:
		push_warning("InventoryBar: inventory_ref is null")
		return

	for c in get_children():
		remove_child(c)
		c.queue_free()
	_slots.clear()

	columns = columns_count
	inventory_ref.slot_count = slot_count

	for i in slot_count:
		var slot := ItemSlot.new()
		slot.inventory = inventory_ref
		slot.index = i
		slot.single_unit_on_receive = single_unit_on_receive
		add_child(slot)
		_slots.append(slot)
		slot.render(inventory_ref.get_slot(i))

	if not inventory_ref.slot_changed.is_connected(_on_slot_changed):
		inventory_ref.slot_changed.connect(_on_slot_changed)
	if not inventory_ref.slot_cleared.is_connected(_on_slot_cleared):
		inventory_ref.slot_cleared.connect(_on_slot_cleared)

func _on_slot_changed(i: int) -> void:
	if i >= 0 and i < _slots.size():
		_slots[i].render(inventory_ref.get_slot(i))

func _on_slot_cleared(i: int) -> void:
	if i >= 0 and i < _slots.size():
		_slots[i].render(null)
