class_name ItemStack
extends RefCounted

var item: ItemDef
var amount: int = 0

func _init(item_def: ItemDef = null, count: int = 0) -> void:
	item = item_def
	amount = count

func duplicate_stack() -> ItemStack:
	return ItemStack.new(item, amount)
