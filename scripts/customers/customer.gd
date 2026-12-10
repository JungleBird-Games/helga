class_name Customer
extends Node

signal served(correct: bool, item: ItemDef)

@export var customer_def: CustomerDef
var requested_item: ItemDef
var is_served: bool = false

func setup_visit(definition: CustomerDef, chosen_item: ItemDef = null) -> void:
	customer_def = definition
	requested_item = chosen_item
	if customer_def == null:
		return
	if requested_item == null:
		var valid_pools: Array[OrderDef] = []
		for pool in customer_def.order_pools:
			if pool != null and not pool.possible_items.is_empty():
				valid_pools.append(pool)
		if not valid_pools.is_empty():
			var selected_pool: OrderDef = valid_pools.pick_random()
			requested_item = selected_pool.choose_item()
	is_served = false

## Клиент забирает ровно один предмет в любом случае.
func receive_item(item: ItemDef) -> bool:
	if is_served or item == null or customer_def == null or requested_item == null:
		return false
	is_served = true
	var correct := item.id == requested_item.id
	if correct:
		Game.add_money(item.sell_price)
	Game.add_reputation(customer_def.correct_order_reputation_change if correct else -customer_def.wrong_order_reputation_change)
	served.emit(correct, item)
	return true

func save_state() -> Dictionary:
	return {
		"customer_def_path": customer_def.resource_path if customer_def != null else "",
		"requested_item_path": requested_item.resource_path if requested_item != null else "",
		"is_served": is_served
	}
