# crafting_system.gd (autoload)
extends Node

signal recipe_matched(recipe: RecipeDef)
signal craft_completed(recipe: RecipeDef, outputs: Array[ItemInstance])
signal craft_failed(reason: String)

var _recipes: Array[RecipeDef] = []
var _defs: Dictionary = {}          # id -> ItemDef

func register_def(d: ItemDef) -> void: _defs[d.id] = d
func register_recipe(r: RecipeDef) -> void: _recipes.append(r)

func find_matches(items: Array[ItemInstance], station: StringName) -> Array[RecipeDef]:
	var out: Array[RecipeDef] = []
	for r in _recipes:
		if r.station_type != &"any" and r.station_type != station: continue
		if _matches(r, items): out.append(r)
	out.sort_custom(func(a, b): return a.priority > b.priority)
	return out

func resolve(items: Array[ItemInstance], station: StringName) -> RecipeDef:
	var m := find_matches(items, station)
	return m[0] if not m.is_empty() else null

func _matches(r: RecipeDef, items: Array[ItemInstance]) -> bool:
	var used: Array[bool] = []
	used.resize(items.size()); used.fill(false)

	if r.ordered:
		# последовательное сопоставление — порядок в items важен
		var idx := 0
		for inp in r.inputs:
			var got := 0
			while idx < items.size() and got < inp.count:
				if _input_matches(inp, items[idx]):
					got += 1; idx += 1
				else:
					return false
			if got < inp.count: return false
		return true

	# жадное (не идеально, но для каркаса достаточно)
	for inp in r.inputs:
		var got := 0
		for i in items.size():
			if used[i]: continue
			if _input_matches(inp, items[i]):
				used[i] = true; got += 1
				if got >= inp.count: break
		if got < inp.count: return false
	return true

func _input_matches(inp: RecipeInput, item: ItemInstance) -> bool:
	if inp.item_id != &"" and item.def.id != inp.item_id: return false
	if inp.required_state != &"" and item.state != inp.required_state: return false
	if not inp.required_tags.is_empty():
		var tag_ok := false
		for t in inp.required_tags:
			if item.def.has_tag(t): tag_ok = true; break
		if not tag_ok: return false
	return true

func make_outputs(recipe: RecipeDef) -> Array[ItemInstance]:
	var arr: Array[ItemInstance] = []
	for o in recipe.outputs:
		var d: ItemDef = _defs.get(o.item_id)
		if d == null: continue
		for i in o.count:
			arr.append(ItemInstance.new(d, o.state))
	return arr
