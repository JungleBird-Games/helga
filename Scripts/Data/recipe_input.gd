# recipe_input.gd — гибкое требование ко входу
class_name RecipeInput
extends Resource

@export var item_id: StringName                  # пусто = любой
@export var required_tags: Array[StringName] = [] # любой из тегов подойдёт
@export var required_state: StringName = &""     # пусто = любое состояние
@export var count: int = 1
