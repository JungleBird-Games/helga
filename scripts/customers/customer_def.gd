class_name CustomerDef
extends Resource

## Тип клиента и набор пулов, из которых выбирается заказ.
@export var id: StringName
@export var display_name: String = "Клиент"
@export var portrait: Texture2D
@export var order_pools: Array[OrderDef] = []
@export_range(0, 1000, 1) var correct_order_reputation_change: int = 5
@export_range(0, 1000, 1) var wrong_order_reputation_change: int = 10
@export var dialogue_phrases: Array[String] = []
