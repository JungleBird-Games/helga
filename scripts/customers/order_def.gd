class_name OrderDef
extends Resource

## Пул вариантов блюда. При появлении клиента из него выбирается один ItemDef.
@export var id: StringName
@export var display_name: String = "Заказ"
@export var possible_items: Array[ItemDef] = []

func choose_item() -> ItemDef:
	var valid_items: Array[ItemDef] = []
	for item in possible_items:
		if item != null:
			valid_items.append(item)
	if valid_items.is_empty():
		return null
	return valid_items[randi_range(0, valid_items.size() - 1)]
