class_name InventoryBar
extends GridContainer

var inventory_ref: Inventory
@export var slot_count: int = 24

var _slots: Array[ItemSlot] = []

func _ready() -> void:
	if inventory_ref == null:
		inventory_ref = PlayerInventory.inventory
	inventory_ref.slot_count = slot_count

	columns = 8
	add_theme_constant_override("h_separation", 6)
	add_theme_constant_override("v_separation", 6)

	for i in slot_count:
		var slot := ItemSlot.new()
		slot.inventory = inventory_ref
		slot.index = i
		add_child(slot)
		_slots.append(slot)
		slot.render(inventory_ref.get_slot(i))

	inventory_ref.slot_changed.connect(_on_slot_changed)
	inventory_ref.slot_cleared.connect(_on_slot_cleared)

func _on_slot_changed(i: int) -> void:
	_slots[i].render(inventory_ref.get_slot(i))

func _on_slot_cleared(i: int) -> void:
	_slots[i].render(null)
