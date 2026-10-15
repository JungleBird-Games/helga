class_name OrderData
extends Resource

@export var order_name: String = ""
# Список блюд, из которых будет выбираться одно
@export var possible_dishes: Array[DishData] = []

# Метод, который выдает финальное блюдо при активации заказа
func roll_dish() -> DishData:
	if possible_dishes.is_empty():
		return null
	return possible_dishes.pick_random()
