-- ============================================================================
-- PROJECT: SmartRecipeAssistant
-- FILE: 09_add_home_legends_recipe_type.sql
-- DESCRIPTION: Idempotently expands recipes.recipe_type CHECK constraint to
--              support 'home_legends' alongside 'granny' and 'classic'.
-- ============================================================================

ALTER TABLE recipes
DROP CONSTRAINT IF EXISTS recipes_recipe_type_check;

ALTER TABLE recipes
ADD CONSTRAINT recipes_recipe_type_check
CHECK (recipe_type IN ('granny', 'classic', 'home_legends'));
