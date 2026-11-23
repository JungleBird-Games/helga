extends Node

## Autoload Game: глобальные деньги, инвентарь и рука.
var money: int = 0
var inventory: Inventory
var hand: PlayerHand

signal money_changed(current_money: int)

func _ready() -> void:
	inventory = Inventory.new()
	inventory.name = "GlobalInventory"
	add_child(inventory)

	hand = PlayerHand.new()
	hand.name = "PlayerHand"
	add_child(hand)
	money_changed.emit(money)

func add_money(amount: int) -> void:
	money = maxi(0, money + amount)
	money_changed.emit(money)
