extends Node

## Добавить этот скрипт в Project Settings -> Globals -> Autoload с именем Game.
@export_range(0, 100, 1) var starting_reputation: int = 50
@export_range(0, 100, 1) var reputation_reward: int = 5
@export_range(0, 100, 1) var reputation_penalty: int = 10

var money: int = 0
var reputation: int = 50
var inventory: Inventory
var hand: PlayerHand

signal economy_changed(money: int, reputation: int)

func _ready() -> void:
	money = 0
	reputation = starting_reputation

	inventory = Inventory.new()
	inventory.name = "GlobalInventory"
	add_child(inventory)

	hand = PlayerHand.new()
	hand.name = "PlayerHand"
	add_child(hand)

	economy_changed.emit(money, reputation)

func add_money(amount: int) -> void:
	money = maxi(0, money + amount)
	economy_changed.emit(money, reputation)

func change_reputation(amount: int) -> void:
	reputation = clampi(reputation + amount, 0, 100)
	economy_changed.emit(money, reputation)
