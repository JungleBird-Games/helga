class_name CraftingStationDef
extends Resource

## Данные типа станции. Экземпляр CraftingStation ссылается на этот ресурс.
@export var id: StringName
@export var display_name: String = "Станция готовки"
@export_range(1, 12, 1) var input_slot_count: int = 3
@export var recipes: Array[RecipeDef] = []
