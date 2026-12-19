class_name RecipeBookPanel
extends PanelContainer

## Самостоятельный виджет: добавь его в свою сцену поверх фонового оформления.
## Перед показом вызови configure() и передай список ресурсов CraftingStationDef.
@export var stations: Array[CraftingStationDef] = []
@export_range(24, 128, 4) var item_icon_size: int = 56

var _selected_chapter: int = 0
var _chapters_row: HBoxContainer
var _recipes_list: VBoxContainer

func _ready() -> void:
	_rebuild()

func configure(values: Array[CraftingStationDef]) -> void:
	stations = values
	_selected_chapter = 0
	if is_node_ready():
		_rebuild()

func select_chapter(index: int) -> void:
	if index < 0 or index >= stations.size():
		return
	_selected_chapter = index
	_rebuild_chapters()
	_rebuild_recipes()

func _rebuild() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 12)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	margin.add_child(root)

	var heading := Label.new()
	heading.text = "Книга рецептов"
	heading.add_theme_font_size_override("font_size", 24)
	heading.add_theme_color_override("font_color", Color.BLACK)
	root.add_child(heading)

	var chapters_scroll := ScrollContainer.new()
	chapters_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	chapters_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	chapters_scroll.custom_minimum_size.y = 42
	root.add_child(chapters_scroll)
	_chapters_row = HBoxContainer.new()
	_chapters_row.add_theme_constant_override("separation", 6)
	chapters_scroll.add_child(_chapters_row)

	var separator := HSeparator.new()
	root.add_child(separator)

	var recipes_scroll := ScrollContainer.new()
	recipes_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(recipes_scroll)
	_recipes_list = VBoxContainer.new()
	_recipes_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_recipes_list.add_theme_constant_override("separation", 8)
	recipes_scroll.add_child(_recipes_list)

	if stations.is_empty():
		_add_message(_recipes_list, "Нет глав. Передай список CraftingStationDef через configure().")
		return

	_selected_chapter = clampi(_selected_chapter, 0, stations.size() - 1)
	_rebuild_chapters()
	_rebuild_recipes()

func _rebuild_chapters() -> void:
	if _chapters_row == null:
		return
	for child in _chapters_row.get_children():
		child.queue_free()
	for i in range(stations.size()):
		var station_def := stations[i]
		if station_def == null:
			continue
		var chapter_button := Button.new()
		chapter_button.text = station_def.display_name
		chapter_button.toggle_mode = true
		chapter_button.button_pressed = i == _selected_chapter
		chapter_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		chapter_button.pressed.connect(select_chapter.bind(i))
		_chapters_row.add_child(chapter_button)

func _rebuild_recipes() -> void:
	if _recipes_list == null:
		return
	for child in _recipes_list.get_children():
		child.queue_free()
	if _selected_chapter < 0 or _selected_chapter >= stations.size():
		return
	var station_def := stations[_selected_chapter]
	if station_def == null:
		_add_message(_recipes_list, "Данные этой главы не назначены.")
		return
	if station_def.recipes.is_empty():
		_add_message(_recipes_list, "В этой главе пока нет рецептов.")
		return
	for recipe in station_def.recipes:
		if recipe == null:
			continue
		_recipes_list.add_child(_create_recipe_card(recipe))

func _create_recipe_card(recipe: RecipeDef) -> Control:
	var card := PanelContainer.new()
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	card.add_child(margin)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	margin.add_child(content)

	var title := Label.new()
	title.text = recipe.display_name if not recipe.display_name.strip_edges().is_empty() else "Без названия"
	title.add_theme_font_size_override("font_size", 17)
	content.add_child(title)

	var composition := HBoxContainer.new()
	composition.alignment = BoxContainer.ALIGNMENT_CENTER
	composition.add_theme_constant_override("separation", 8)
	content.add_child(composition)

	var ingredients := HFlowContainer.new()
	ingredients.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ingredients.add_theme_constant_override("h_separation", 8)
	ingredients.add_theme_constant_override("v_separation", 4)
	composition.add_child(ingredients)
	for i in range(recipe.inputs.size()):
		var item := recipe.inputs[i]
		if item == null:
			continue
		if i > 0:
			var plus := Label.new()
			plus.text = "+"
			plus.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			ingredients.add_child(plus)
		ingredients.add_child(_create_item_view(item))

	var arrow := Label.new()
	arrow.text = "→"
	arrow.add_theme_font_size_override("font_size", 24)
	arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	composition.add_child(arrow)

	if recipe.output != null:
		composition.add_child(_create_item_view(recipe.output))
	else:
		_add_message(composition, "Нет результата")
	return card

func _create_item_view(item: ItemDef) -> Control:
	var column := VBoxContainer.new()
	column.custom_minimum_size.x = item_icon_size + 12
	column.add_theme_constant_override("separation", 3)
	column.alignment = BoxContainer.ALIGNMENT_CENTER

	var icon_frame := PanelContainer.new()
	icon_frame.custom_minimum_size = Vector2(item_icon_size, item_icon_size)
	icon_frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(icon_frame)
	
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	icon_frame.add_child(margin)
	
	if item.icon != null:
		var texture := TextureRect.new()
		texture.texture = item.icon
		texture.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
		texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		texture.custom_minimum_size = Vector2(item_icon_size, item_icon_size)
		margin.add_child(texture)
	else:
		var fallback := Label.new()
		fallback.text = "?"
		fallback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		fallback.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		fallback.custom_minimum_size = Vector2(item_icon_size, item_icon_size)
		icon_frame.add_child(fallback)

	var name := Label.new()
	name.text = item.display_name
	name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name.custom_minimum_size.x = item_icon_size + 12
	column.add_child(name)
	return column

func _add_message(parent: Node, message: String) -> void:
	var label := Label.new()
	label.text = message
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(label)
