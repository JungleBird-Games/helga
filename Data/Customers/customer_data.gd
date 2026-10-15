class_name CustomerData
extends Resource

@export var customer_type_name: String = "Обычный клиент"
@export var visual_skin: Texture2D # Ссылка на спрайт 

# Список заказов, которые этот тип клиента может захотеть
@export var possible_orders: Array[OrderData] = []

# Метод, выбирающий один случайный заказ
func roll_order() -> OrderData:
	if possible_orders.is_empty():
		return null
	return possible_orders.pick_random()
