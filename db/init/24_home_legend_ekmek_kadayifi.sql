-- ============================================================================
-- PROJECT: SmartRecipeAssistant
-- FILE: 24_home_legend_ekmek_kadayifi.sql
-- DESCRIPTION: Adds "Ekmek Kadayıfı" to the 'home_legends' category with
--              bilingual (TR + EN) ingredients, steps, and allergen flags.
-- ============================================================================

INSERT INTO recipes (id, title_key, recipe_type, image_url, tag_keys, conflicting_allergens, base_recipe_json)
VALUES (
    'home_legend_ekmek_kadayifi_001',
    'RECIPES.HOME_EKMEK_KADAYIFI',
    'home_legends',
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRFIZeJXMUHVkO_mSgBIy3qnPQg3nXZHnNc8_OPPx5WSw&s=10',
    ARRAY['RECIPES.TAGS.HOME_LEGENDS', 'RECIPES.TAGS.DESSERT', 'RECIPES.TAGS.CONTAINS_GLUTEN'],
    ARRAY['no_gluten', 'no_wheat'],
    '{
        "servings": 10,
        "prep_time_min": 50,
        "source_url": null,
        "source_label": "Home Legends — Aile Mutfağı",
        "source_note_tr": "Home Legends aile ve ev mutfağından, küçük boy ekmek kadayıfıyla daha iyi sonuç veren klasik ev yapımı Ekmek Kadayıfı tarifi.",
        "source_note_en": "From the Home Legends family kitchen—traditional homemade Ekmek Kadayıfı (best prepared with a small-sized ekmek kadayıfı base).",
        "ingredients": [
            {"item": "Ekmek kadayıfı (küçük boy tercih edilir)", "item_en": "Ekmek kadayıfı base (small size recommended)", "amount": "1 adet", "amount_en": "1", "allergen_flag": "no_gluten"},
            {"item": "Toz şeker (kestirme / şerbet için)", "item_en": "Granulated sugar (for syrup)", "amount": "2 kg", "amount_en": "2 kg", "allergen_flag": null},
            {"item": "Su (yıkama, ıslatma ve şerbet için)", "item_en": "Water (for rinsing, soaking, and syrup)", "amount": "Yeterince", "amount_en": "As needed", "allergen_flag": null}
        ],
        "steps": [
            "2 kg şekerle normal bir kestirme (şerbet) hazırlayın.",
            "Ekmek kadayıfını önce çeşme altında yıkayın, ardından sıcak suyla biraz ıslatıp yumuşatın.",
            "Hazırlanan kestirmeyi üzerine dökün ve şerbetini çekip koyulaşana kadar ocakta kaynatın (küçük boy ekmek kadayıfı ile daha iyi sonuç alınır)."
        ],
        "steps_en": [
            "Prepare a standard syrup (kestirme) using 2 kg of granulated sugar and water.",
            "First rinse the ekmek kadayıfı base under running tap water, then lightly soak it with warm water to soften.",
            "Pour the prepared syrup over the base and simmer/boil until absorbed and thickened (using a small-sized ekmek kadayıfı yields the best result)."
        ]
    }'::jsonb
)
ON CONFLICT (id) DO UPDATE SET
    title_key = EXCLUDED.title_key,
    recipe_type = EXCLUDED.recipe_type,
    image_url = EXCLUDED.image_url,
    tag_keys = EXCLUDED.tag_keys,
    conflicting_allergens = EXCLUDED.conflicting_allergens,
    base_recipe_json = EXCLUDED.base_recipe_json;
