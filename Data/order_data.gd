class_name OrderData
extends Resource

@export var id: int = 0
@export var dishes: Array[DishData] = []

func _init(p_id: int = 0, p_dishes: Array[DishData] = []):
		self.id = p_id
		self.dishes = p_dishes

func get_total_price() -> float:
	var total = 0.0
	for dish in dishes:
		if dish: total += dish.price
	return total
