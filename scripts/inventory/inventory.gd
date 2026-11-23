class_name Inventory
extends SlotContainer

@export_range(1, 100, 1) var inventory_size: int = 24
@export_range(1, 999, 1) var default_stack_limit: int = 99

func _ready() -> void:
	setup(inventory_size, default_stack_limit)
