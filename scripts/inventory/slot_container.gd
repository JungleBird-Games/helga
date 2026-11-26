class_name SlotContainer
extends Node

## Общая модель хранения для инвентаря, руки, входов и выхода станции.
signal changed

@export_range(1, 100, 1) var slot_count: int = 1
@export_range(1, 999, 1) var stack_limit: int = 99

var slots: Array[ItemStack] = []
var is_ready: bool = false

func _ready() -> void:
	setup(slot_count, stack_limit)

func setup(count: int, max_stack: int = 99) -> void:
	slot_count = maxi(0, count)
	stack_limit = maxi(1, max_stack)
	slots.clear()
	for _i in range(slot_count):
		slots.append(null)
	is_ready = true
	changed.emit()

func get_item(index: int) -> ItemDef:
	if not _valid_index(index) or slots[index] == null:
		return null
	return slots[index].item

func get_amount(index: int) -> int:
	if not _valid_index(index) or slots[index] == null:
		return 0
	return slots[index].amount

func get_stack(index: int) -> ItemStack:
	if not _valid_index(index) or slots[index] == null:
		return null
	return slots[index].duplicate_stack()

func get_items_as_array() -> Array[ItemDef]:
	var result: Array[ItemDef] = []
	for stack in slots:
		if stack != null:
			for _i in range(stack.amount):
				result.append(stack.item)
	return result

## Добавляет предметы в конкретный слот либо автоматически ищет место.
## Возвращает количество, которое не поместилось.
func add_item(item: ItemDef, amount: int = 1, preferred_index: int = -1) -> int:
	if item == null or amount <= 0:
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

## Забирает до amount экземпляров и возвращает их описание.
func take_item(index: int, amount: int = 1) -> ItemDef:
	var stack := take_stack(index, amount)
	return stack.item if stack != null else null

## Забирает до amount экземпляров и возвращает отдельную стопку.
func take_stack(index: int, amount: int = -1) -> ItemStack:
	if not _valid_index(index) or slots[index] == null:
		return null
	var source := slots[index]
	var taken := source.amount if amount < 0 else mini(amount, source.amount)
	if taken <= 0:
		return null
	var result := ItemStack.new(source.item, taken)
	source.amount -= taken
	if source.amount <= 0:
		slots[index] = null
	changed.emit()
	return result

func clear_slot(index: int) -> void:
	if not _valid_index(index) or slots[index] == null:
		return
	slots[index] = null
	changed.emit()

func can_store(item: ItemDef, amount: int, index: int) -> bool:
	return _valid_index(index) and item != null and amount > 0 and _capacity_for(index, item) >= amount

func can_store_stack(stack: ItemStack, index: int) -> bool:
	if stack == null or not _valid_index(index) or stack.item == null:
		return false
	return stack.amount > 0 and stack.amount <= mini(stack_limit, stack.item.max_stack_size)

## Заменяет содержимое слота. Проверяет лимит без учёта текущей стопки.
func set_stack(index: int, stack: ItemStack) -> bool:
	if not _valid_index(index):
		return false
	if stack != null and not can_store_stack(stack, index):
		return false
	slots[index] = stack.duplicate_stack() if stack != null else null
	changed.emit()
	return true

## Перемещает предметы между контейнерами. Остаток остаётся в источнике.
func transfer_to(source_index: int, target: SlotContainer, target_index: int, amount: int = -1) -> int:
	if target == null or target == self or not _valid_index(source_index) or not target._valid_index(target_index):
		return 0
	if slots[source_index] == null:
		return 0
	var source := slots[source_index]
	var requested := source.amount if amount < 0 else mini(amount, source.amount)
	var accepted := target._capacity_for(target_index, source.item)
	accepted = mini(accepted, requested)
	if accepted <= 0:
		return 0
	var item := source.item
	target._add_to_slot(target_index, item, accepted)
	source.amount -= accepted
	if source.amount <= 0:
		slots[source_index] = null
	changed.emit()
	target.changed.emit()
	return accepted

func serialize_slots() -> Array:
	var result: Array = []
	for stack in slots:
		if stack == null or stack.item == null:
			result.append(null)
		else:
			result.append({"item_path": stack.item.resource_path, "amount": stack.amount})
	return result

func restore_slots(data: Array) -> void:
	for i in range(slot_count):
		slots[i] = null
	for i in range(mini(data.size(), slot_count)):
		if typeof(data[i]) != TYPE_DICTIONARY:
			continue
		var entry: Dictionary = data[i]
		var path := str(entry.get("item_path", ""))
		var amount := int(entry.get("amount", 0))
		if path.is_empty() or amount <= 0:
			continue
		var item := load(path) as ItemDef
		if item != null:
			var accepted := mini(amount, _capacity_for(i, item))
			if accepted > 0:
				slots[i] = ItemStack.new(item, accepted)
	changed.emit()

func _capacity_for(index: int, item: ItemDef) -> int:
	if not _valid_index(index) or item == null:
		return 0
	var limit := mini(stack_limit, item.max_stack_size)
	if slots[index] == null:
		return limit
	if slots[index].item.id != item.id:
		return 0
	return maxi(0, limit - slots[index].amount)

func _add_to_slot(index: int, item: ItemDef, amount: int) -> int:
	var accepted := mini(amount, _capacity_for(index, item))
	if accepted <= 0:
		return amount
	if slots[index] == null:
		slots[index] = ItemStack.new(item, accepted)
	else:
		slots[index].amount += accepted
	return amount - accepted

func _valid_index(index: int) -> bool:
	return index >= 0 and index < slot_count
