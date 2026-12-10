extends Node

## Autoload Game: общее состояние игрока и предмет, удерживаемый курсором.
signal money_changed(current_money: int)
signal reputation_changed(current_reputation: int)
signal cursor_changed

var money: int = 0
var reputation: int = 0
var inventory: Inventory
var hand: PlayerHand
var cursor_stack: ItemStack
var _cursor_layer: CanvasLayer
var _cursor_panel: PanelContainer
var _cursor_icon: TextureRect
var _cursor_label: Label

func _ready() -> void:
	randomize()
	inventory = Inventory.new()
	inventory.name = "GlobalInventory"
	add_child(inventory)
	hand = PlayerHand.new()
	hand.name = "PlayerHand"
	add_child(hand)
	_build_cursor_view()
	money_changed.emit(money)
	reputation_changed.emit(reputation)
	cursor_changed.emit()

func _process(_delta: float) -> void:
	if _cursor_panel != null and cursor_stack != null:
		_cursor_panel.position = get_viewport().get_mouse_position() + Vector2(18, 18)

func add_money(amount: int) -> void:
	money = maxi(0, money + amount)
	money_changed.emit(money)

func add_reputation(amount: int) -> void:
	reputation = clampi(reputation + amount, 0, 1000)
	reputation_changed.emit(reputation)

## Клик по слоту. ЛКМ берёт/кладёт стопку, ПКМ — один предмет.
func click_slot(container: SlotContainer, index: int, right_click: bool = false) -> void:
	if container == null or index < 0 or index >= container.slot_count:
		return
	var target_item := container.get_item(index)
	if cursor_stack == null:
		if target_item == null:
			return
		var amount := 1 if right_click else -1
		cursor_stack = container.take_stack(index, amount)
		cursor_changed.emit()
		return

	if target_item == null:
		var amount_to_place := 1 if right_click else cursor_stack.amount
		var leftover := container.add_item(cursor_stack.item, amount_to_place, index)
		var placed := amount_to_place - leftover
		cursor_stack.amount -= placed
		if cursor_stack.amount <= 0:
			cursor_stack = null
		cursor_changed.emit()
		return

	if target_item.id == cursor_stack.item.id:
		var amount_to_place := 1 if right_click else cursor_stack.amount
		var leftover := container.add_item(cursor_stack.item, amount_to_place, index)
		var placed := amount_to_place - leftover
		cursor_stack.amount -= placed
		if cursor_stack.amount <= 0:
			cursor_stack = null
		cursor_changed.emit()
		return

	if right_click:
		return

	# ЛКМ по другому предмету: обмен, только если вся стопка помещается в слот.
	var old_stack := container.get_stack(index)
	if old_stack == null or not container.can_store_stack(cursor_stack, index):
		return
	container.set_stack(index, cursor_stack)
	cursor_stack = old_stack
	cursor_changed.emit()

func give_cursor_item_to_customer(customer) -> bool:
	if customer == null or cursor_stack == null or cursor_stack.amount <= 0:
		return false
	var item := cursor_stack.item
	if not customer.receive_item(item):
		return false
	cursor_stack.amount -= 1
	if cursor_stack.amount <= 0:
		cursor_stack = null
	cursor_changed.emit()
	return true

func return_cursor_to_inventory() -> void:
	if cursor_stack == null:
		return
	var remaining := inventory.add_item(cursor_stack.item, cursor_stack.amount)
	if remaining <= 0:
		cursor_stack = null
	else:
		cursor_stack.amount = remaining
	cursor_changed.emit()

func save_state() -> Dictionary:
	var cursor_data = null
	if cursor_stack != null and cursor_stack.item != null:
		cursor_data = {"item_path": cursor_stack.item.resource_path, "amount": cursor_stack.amount}
	return {
		"money": money,
		"reputation": reputation,
		"inventory": inventory.serialize_slots(),
		"hand": hand.serialize_slots(),
		"cursor": cursor_data
	}

func load_state(data: Dictionary) -> void:
	money = int(data.get("money", 0))
	reputation = clampi(int(data.get("reputation", 0)), 0, 1000)
	inventory.restore_slots(data.get("inventory", []))
	hand.restore_slots(data.get("hand", []))
	cursor_stack = null
	var cursor_data = data.get("cursor", null)
	if typeof(cursor_data) == TYPE_DICTIONARY:
		var path := str(cursor_data.get("item_path", ""))
		var item := load(path) as ItemDef if not path.is_empty() else null
		var amount := int(cursor_data.get("amount", 0))
		if item != null and amount > 0:
			cursor_stack = ItemStack.new(item, mini(amount, item.max_stack_size))
	money_changed.emit(money)
	reputation_changed.emit(reputation)
	cursor_changed.emit()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		return_cursor_to_inventory()

func _build_cursor_view() -> void:
	_cursor_layer = CanvasLayer.new()
	_cursor_layer.layer = 100
	add_child(_cursor_layer)
	_cursor_panel = PanelContainer.new()
	_cursor_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cursor_panel.visible = false
	_cursor_layer.add_child(_cursor_panel)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cursor_panel.add_child(row)
	_cursor_icon = TextureRect.new()
	_cursor_icon.custom_minimum_size = Vector2(32, 32)
	_cursor_icon.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	_cursor_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_cursor_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_cursor_icon)
	_cursor_label = Label.new()
	_cursor_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_cursor_label)
	cursor_changed.connect(_refresh_cursor_view)

func _refresh_cursor_view() -> void:
	if _cursor_panel == null:
		return
	_cursor_panel.visible = cursor_stack != null
	if cursor_stack == null:
		return
	_cursor_icon.texture = cursor_stack.item.icon
	_cursor_label.text = "%s ×%d" % [cursor_stack.item.display_name, cursor_stack.amount]
