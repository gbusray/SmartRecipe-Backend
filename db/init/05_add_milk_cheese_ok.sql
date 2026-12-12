-- ============================================================================
-- PROJECT: SmartRecipeAssistant
-- FILE: 05_add_milk_cheese_ok.sql
-- DESCRIPTION: Idempotent addition of 'no_milk_cheese_ok' restriction for users
--              who cannot consume liquid milk/cream/yogurt but tolerate cheese.
-- ============================================================================

INSERT INTO dietary_restrictions (code, i18n_key, description)
VALUES (
    'no_milk_cheese_ok',
    'ALLERGENS.NO_MILK_CHEESE_OK',
    'Excludes all dairy products (milk, yogurt, cream, butter, kefir), while cheese and cheese derivatives are tolerated and allowed.'
)
ON CONFLICT (code) DO UPDATE SET
    i18n_key = EXCLUDED.i18n_key,
    description = EXCLUDED.description;
