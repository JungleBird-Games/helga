class_name Inventory
extends RefCounted

signal slot_changed(index: int)
signal slot_cleared(index: int)

var slot_count: int
var _slots: Array[ItemInstance] = []
var filter_tags: Array[StringName] = []

func _init(count: int = 24) -> void:
	slot_count = count
	_slots.resize(slot_count)
	_slots.fill(null)

# ---------- чтение ----------
func get_slot(i: int) -> ItemInstance:
	return _slots[i] if i >= 0 and i < slot_count else null

func is_empty() -> bool:
	return _slots.all(func(s): return s == null)

func get_items() -> Array[ItemInstance]:
	var arr: Array[ItemInstance] = []
	for s in _slots:
		if s != null: arr.append(s)
	return arr

func count_of(def_id: StringName, state: StringName = &"") -> int:
	var n := 0
	for s in _slots:
		if s == null: continue
		if s.def.id != def_id: continue
		if state != &"" and s.state != state: continue
		n += s.count
	return n

func accepts(item: ItemInstance) -> bool:
	if item == null: return false
	if filter_tags.is_empty(): return true
	for t in filter_tags:
		if item.def.has_tag(t): return true
	return false

# ---------- изменение ----------
func add(item: ItemInstance) -> bool:
	if not accepts(item): return false
	for i in slot_count:
		var s := _slots[i]
		if s != null and s.can_merge_with(item):
			s.count += item.count
			slot_changed.emit(i)
			return true
	for i in slot_count:
		if _slots[i] == null:
			_slots[i] = item
			slot_changed.emit(i)
			return true
	return false

func remove_at(index: int, amount: int = -1) -> ItemInstance:
	var s := _slots[index]
	if s == null: return null
	var take := s.count if amount < 0 else mini(amount, s.count)
	var out := ItemInstance.new(s.def, s.state, take)
	s.count -= take
	if s.count <= 0:
		_slots[index] = null
		slot_cleared.emit(index)
	else:
		slot_changed.emit(index)
	return out

# Прямая вставка в конкретный слот (для drag-and-drop). Возвращает прежнее содержимое.
func place_at(index: int, item: ItemInstance) -> ItemInstance:
	var prev := _slots[index]
	_slots[index] = item
	slot_changed.emit(index)
	return prev

func swap_slots(other: Inventory, my_index: int, other_index: int) -> void:
	var tmp := _slots[my_index]
	_slots[my_index] = other._slots[other_index]
	other._slots[other_index] = tmp

	slot_changed.emit(my_index)
	if other == self:
		if other_index != my_index:
			slot_changed.emit(other_index)
	else:
		other.slot_changed.emit(other_index)

# Переносит слот целиком. Атомарно: при отказе предмет остаётся на месте.
func transfer_to(other: Inventory, index: int) -> bool:
	var item := _slots[index]
	if item == null: return false
	var ok := other.add(item)
	if not ok: return false
	_slots[index] = null
	slot_cleared.emit(index)
	return true
