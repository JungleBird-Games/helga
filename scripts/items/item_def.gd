class_name ItemDef
extends Resource

## Уникальный идентификатор. Используется рецептами и заказами клиентов.
@export var id: StringName
@export var display_name: String = "New item"
@export var icon: Texture2D
@export_range(0, 999999, 1) var sell_price: int = 0
@export var tags: Array[StringName] = []
