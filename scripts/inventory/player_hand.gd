class_name PlayerHand
extends SlotContainer

## Три слота руки. Стопки разрешены, ограничение задаётся ItemDef.max_stack_size.
func _init() -> void:
	slot_count = 5
	stack_limit = 99
