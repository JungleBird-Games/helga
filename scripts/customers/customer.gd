class_name Customer
extends Node

signal served(correct: bool, item: ItemDef, attitude: int)

@export var customer_def: CustomerDef
var requested_item: ItemDef
var attitude: int = 50
var is_served: bool = false

func setup_visit(definition: CustomerDef, chosen_item: ItemDef = null, saved_attitude: int = -1) -> void:
	customer_def = definition
	if customer_def == null:
		requested_item = null
		return
	requested_item = chosen_item
	if requested_item == null and customer_def.order_pool != null:
		requested_item = customer_def.order_pool.choose_item()
	attitude = customer_def.starting_attitude if saved_attitude < 0 else clampi(saved_attitude, 0, 100)
	is_served = false

## Клиент забирает ровно один предмет в любом случае.
func receive_item(item: ItemDef) -> bool:
	if is_served or item == null or customer_def == null or requested_item == null:
		return false
	is_served = true
	var correct := item.id == requested_item.id
	if correct:
		Game.add_money(item.sell_price)
		attitude = clampi(attitude + customer_def.correct_order_attitude_change, 0, 100)
	else:
		attitude = clampi(attitude - customer_def.wrong_order_attitude_change, 0, 100)
	served.emit(correct, item, attitude)
	return true

func save_state() -> Dictionary:
	return {
		"customer_def_path": customer_def.resource_path if customer_def != null else "",
		"requested_item_path": requested_item.resource_path if requested_item != null else "",
		"attitude": attitude,
		"is_served": is_served
	}
