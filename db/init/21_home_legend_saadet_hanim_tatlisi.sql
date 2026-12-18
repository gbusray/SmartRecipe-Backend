-- ============================================================================
-- PROJECT: SmartRecipeAssistant
-- FILE: 21_home_legend_saadet_hanim_tatlisi.sql
-- DESCRIPTION: Adds "Saadet Hanımın Tatlısı" to the 'home_legends' category
--              with bilingual (TR + EN) ingredients, steps, and allergen flags.
-- ============================================================================

INSERT INTO recipes (id, title_key, recipe_type, image_url, tag_keys, conflicting_allergens, base_recipe_json)
VALUES (
    'home_legend_saadet_hanim_tatlisi_001',
    'RECIPES.HOME_SAADET_HANIM_TATLISI',
    'home_legends',
    '/images/recipes/saadet-hanim-tatlisi.jpg',
    ARRAY['RECIPES.TAGS.HOME_LEGENDS', 'RECIPES.TAGS.DESSERT', 'RECIPES.TAGS.CONTAINS_GLUTEN', 'RECIPES.TAGS.CONTAINS_DAIRY', 'RECIPES.TAGS.CONTAINS_EGG'],
    ARRAY['no_dairy', 'no_egg', 'no_walnut', 'no_gluten', 'no_wheat'],
    '{
        "servings": 16,
        "prep_time_min": 55,
        "source_url": null,
        "source_label": "Home Legends — Aile Mutfağı",
        "source_note_tr": "Home Legends aile ve ev mutfağından, yoğurtlu ve cevizli hamuru tepside dilimlenerek pişirilen, ılık şerbetiyle buluşan Saadet Hanım\u0027ın Tatlısı tarifi.",
        "source_note_en": "From the Home Legends family kitchen—Mrs. Saadet\u0027s beloved yogurt-and-walnut tray pastry, sliced before baking and soaked while both cake and syrup are lukewarm.",
        "ingredients": [
            {"item": "Margarin (eritilecek)", "item_en": "Margarine or butter (melted)", "amount": "250 gr", "amount_en": "250 g", "allergen_flag": "no_dairy"},
            {"item": "Yumurta", "item_en": "Egg", "amount": "1 adet", "amount_en": "1", "allergen_flag": "no_egg"},
            {"item": "Yoğurt", "item_en": "Yogurt", "amount": "1 yemek kaşığı", "amount_en": "1 tbsp", "allergen_flag": "no_dairy"},
            {"item": "Ceviz içi", "item_en": "Walnut kernels", "amount": "1 su bardağı", "amount_en": "1 cup", "allergen_flag": "no_walnut"},
            {"item": "Kabartma tozu", "item_en": "Baking powder", "amount": "1 paket", "amount_en": "1 packet (~10 g)", "allergen_flag": null},
            {"item": "Vanilya", "item_en": "Vanilla sugar", "amount": "1 paket", "amount_en": "1 packet", "allergen_flag": null},
            {"item": "Un", "item_en": "All-purpose flour", "amount": "Aldığı kadar", "amount_en": "As needed for soft dough", "allergen_flag": "no_gluten"},
            {"item": "Toz şeker (şerbet için)", "item_en": "Granulated sugar (for syrup)", "amount": "1,5 su bardağı", "amount_en": "1.5 cups", "allergen_flag": null},
            {"item": "Su (şerbet için)", "item_en": "Water (for syrup)", "amount": "3 su bardağı", "amount_en": "3 cups", "allergen_flag": null}
        ],
        "steps": [
            "Margarini eritin; yumurta, yoğurt, ceviz, kabartma tozu, vanilya ve aldığı kadar unla yoğurarak hamuru hazırlayın.",
            "Hamuru yağlanmış fırın tepsisine yayın ve dilimleyin.",
            "175°C fırında ağır ateşte pişirin.",
            "Şeker ve suyu kaynatıp hazırlayın; tatlı ve şerbet ikisi de ılıkken şerbeti dökün."
        ],
        "steps_en": [
            "Melt the margarine; combine with the egg, yogurt, chopped walnuts, baking powder, vanilla, and enough flour to knead a soft dough.",
            "Spread the dough evenly into a greased baking tray and score/slice into squares or diamonds.",
            "Bake slowly in a preheated 175°C oven until evenly golden.",
            "Boil the sugar and water to prepare the syrup; pour the lukewarm syrup over the lukewarm baked pastry, let absorb, and serve."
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
