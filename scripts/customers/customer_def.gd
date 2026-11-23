class_name CustomerDef
extends Resource

## Тип/архетип клиента. Его личное отношение хранится не здесь, а в Customer.
@export var id: StringName
@export var display_name: String = "Клиент"
@export var portrait: Texture2D
@export var requested_item: ItemDef
@export_range(0, 100, 1) var starting_attitude: int = 50
@export_range(0, 100, 1) var correct_order_attitude_change: int = 5
@export_range(0, 100, 1) var wrong_order_attitude_change: int = 10
