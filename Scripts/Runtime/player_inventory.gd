extends Node

var inventory: Inventory

func _ready() -> void:
	inventory = Inventory.new(24)
