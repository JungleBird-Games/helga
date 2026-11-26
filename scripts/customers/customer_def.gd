class_name CustomerDef
extends Resource

## Архетип/тип клиента. Каждый визит создаёт отдельный Customer с личным отношением.
@export var id: StringName
@export var display_name: String = "Клиент"
@export var portrait: Texture2D
@export var order_pool: OrderDef
@export_range(0, 100, 1) var starting_attitude: int = 50
@export_range(0, 100, 1) var correct_order_attitude_change: int = 5
@export_range(0, 100, 1) var wrong_order_attitude_change: int = 10
