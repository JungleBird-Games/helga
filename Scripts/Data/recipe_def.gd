# recipe_def.gd
class_name RecipeDef
extends Resource

@export var id: StringName
@export var inputs: Array[RecipeInput] = []
@export var outputs: Array[RecipeOutput] = []
@export var station_type: StringName = &"any"    # &"cutting_board", &"pan", &"oven"…
@export var priority: int = 0                     # разрешение неоднозначностей
@export var ordered: bool = false                 # важен ли порядок добавления

# Процессный крафт (если duration > 0)
@export var duration: float = 0.0                 # 0 = мгновенный
@export var perfect_window: float = 0.0           # окно «идеально» до burn_time
@export var burn_at: float = 0.0                  # когда превращается в уголь
