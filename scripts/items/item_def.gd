class_name ItemDef
extends Resource

## Описание одного вида предмета. Сами экземпляры хранятся в ItemStack.
@export var id: StringName
@export var display_name: String = "New item"
@export var icon: Texture2D
@export_range(0, 999999, 1) var sell_price: int = 0
@export_range(1, 999, 1) var max_stack_size: int = 99
@export var tags: Array[StringName] = []
