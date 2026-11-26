class_name StartingItemDef
extends Resource

## Один элемент стартового набора тестовой сцены.
@export var item: ItemDef
@export_range(1, 999, 1) var amount: int = 1
