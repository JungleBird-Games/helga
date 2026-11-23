class_name Customer
extends Node

signal served(correct: bool, item: ItemDef)

@export var requested_item: ItemDef
var is_served: bool = false

## Возвращает true, если клиент обработал передачу предмета.
## Предмет забирается и при правильном, и при неправильном заказе.
func receive_item(item: ItemDef) -> bool:
	if is_served or item == null or requested_item == null:
		return false

	is_served = true
	var correct := item.id == requested_item.id
	if correct:
		Game.add_money(item.sell_price)
		Game.change_reputation(Game.reputation_reward)
	else:
		Game.change_reputation(-Game.reputation_penalty)

	served.emit(correct, item)
	return true
