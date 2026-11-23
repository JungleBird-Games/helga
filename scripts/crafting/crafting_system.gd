class_name CraftingSystem
extends RefCounted

static func find_recipe(recipes: Array[RecipeDef], ingredients: Array[ItemDef]) -> RecipeDef:
	for recipe in recipes:
		if recipe != null and recipe.matches(ingredients):
			return recipe
	return null
