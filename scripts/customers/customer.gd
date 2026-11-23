class_name Customer
extends Node

signal served(correct: bool, item: ItemDef, attitude: int)

@export var customer_def: CustomerDef

var attitude: int = 50
var is_served: bool = false

func _ready() -> void:
	if customer_def != null:
		attitude = customer_def.starting_attitude

## Клиент забирает предмет в любом случае. Деньги начисляются только за верный заказ.
func receive_item(item: ItemDef) -> bool:
	if is_served or item == null or customer_def == null or customer_def.requested_item == null:
		return false
	is_served = true
	var correct := item.id == customer_def.requested_item.id
	if correct:
		Game.add_money(item.sell_price)
		attitude = clampi(attitude + customer_def.correct_order_attitude_change, 0, 100)
	else:
		attitude = clampi(attitude - customer_def.wrong_order_attitude_change, 0, 100)
	served.emit(correct, item, attitude)
	return true
