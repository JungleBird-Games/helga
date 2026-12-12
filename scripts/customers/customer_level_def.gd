class_name CustomerLevelDef
extends Resource

## Уровень расширяет общий пул типов клиентов, доступных с этого уровня.
@export_range(0, 6, 1) var level: int = 0
@export_range(0, 1000, 1) var required_reputation: int = 0
@export var added_customers: Array[CustomerDef] = []

# Число посетителей за день
@export var customer_number_range := Vector2i(0, 1) # x = min, y = max
