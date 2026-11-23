class_name SlotContainer
extends Node

## Общая модель слотов. UI обращается к ней, но не хранит предметы самостоятельно.
signal changed

var slot_count: int = 0
var stack_limit: int = 1
var slots: Array[ItemStack] = []
var locked: bool = false

func setup(count: int, max_stack: int = 1) -> void:
	slot_count = maxi(0, count)
	stack_limit = maxi(1, max_stack)
	slots.clear()
	for _i in range(slot_count):
		slots.append(null)
	changed.emit()

func get_item(index: int) -> ItemDef:
	if not _valid_index(index) or slots[index] == null:
		return null
	return slots[index].item

func get_amount(index: int) -> int:
	if not _valid_index(index) or slots[index] == null:
		return 0
	return slots[index].amount

func get_items_as_array() -> Array[ItemDef]:
	var result: Array[ItemDef] = []
	for stack in slots:
		if stack != null:
			for _i in range(stack.amount):
				result.append(stack.item)
	return result

## Добавляет предметы, возвращает количество, которое не поместилось.
func add_item(item: ItemDef, amount: int = 1, preferred_index: int = -1) -> int:
	if locked or item == null or amount <= 0:
		return amount

	var remaining := amount
	if preferred_index >= 0:
		if not _valid_index(preferred_index):
			return remaining
		remaining = _add_to_slot(preferred_index, item, remaining)
	else:
		for i in range(slot_count):
			if slots[i] != null and slots[i].item.id == item.id:
				remaining = _add_to_slot(i, item, remaining)
				if remaining == 0:
					changed.emit()
					return 0
		for i in range(slot_count):
			if slots[i] == null:
				remaining = _add_to_slot(i, item, remaining)
				if remaining == 0:
					break

	if remaining != amount:
		changed.emit()
	return remaining

## Забирает указанное количество из слота и возвращает описание предмета.
func take_item(index: int, amount: int = 1) -> ItemDef:
	if locked or not _valid_index(index) or slots[index] == null or amount <= 0:
		return null
	var stack := slots[index]
	var taken := mini(amount, stack.amount)
	var item := stack.item
	stack.amount -= taken
	if stack.amount <= 0:
		slots[index] = null
	changed.emit()
	return item

## Переносит максимум amount предметов. Остаток остаётся в исходном слоте.
func transfer_to(source_index: int, target: SlotContainer, target_index: int, amount: int = -1) -> int:
	if locked or target == null or target == self or not _valid_index(source_index):
		return 0
	if slots[source_index] == null or not target._valid_index(target_index) or target.locked:
		return 0

	var source_stack := slots[source_index]
	var requested := source_stack.amount if amount < 0 else mini(amount, source_stack.amount)
	var accepted := target._get_transfer_amount(target_index, source_stack.item, requested)
	if accepted <= 0:
		return 0

	var item := source_stack.item
	target._add_to_slot(target_index, item, accepted)
	source_stack.amount -= accepted
	if source_stack.amount <= 0:
		slots[source_index] = null
	changed.emit()
	target.changed.emit()
	return accepted

func can_receive(item: ItemDef, amount: int, index: int) -> bool:
	return not locked and item != null and _valid_index(index) and _get_transfer_amount(index, item, amount) > 0

func _get_transfer_amount(index: int, item: ItemDef, amount: int) -> int:
	if locked or not _valid_index(index) or item == null or amount <= 0:
		return 0
	var limit := mini(stack_limit, item.max_stack_size)
	if slots[index] == null:
		return mini(amount, limit)
	if slots[index].item.id != item.id:
		return 0
	return mini(amount, maxi(0, limit - slots[index].amount))

func _add_to_slot(index: int, item: ItemDef, amount: int) -> int:
	var accepted := _get_transfer_amount(index, item, amount)
	if accepted <= 0:
		return amount
	if slots[index] == null:
		slots[index] = ItemStack.new(item, accepted)
	else:
		slots[index].amount += accepted
	return amount - accepted

func _valid_index(index: int) -> bool:
	return index >= 0 and index < slot_count
