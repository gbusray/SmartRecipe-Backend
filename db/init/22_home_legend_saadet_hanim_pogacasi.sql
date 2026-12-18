-- ============================================================================
-- PROJECT: SmartRecipeAssistant
-- FILE: 22_home_legend_saadet_hanim_pogacasi.sql
-- DESCRIPTION: Adds "Saadet Hanımın Poğaçası" to the 'home_legends' category
--              with bilingual (TR + EN) ingredients, steps, and allergen flags.
-- ============================================================================

INSERT INTO recipes (id, title_key, recipe_type, image_url, tag_keys, conflicting_allergens, base_recipe_json)
VALUES (
    'home_legend_saadet_hanim_pogacasi_001',
    'RECIPES.HOME_SAADET_HANIM_POGACASI',
    'home_legends',
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSUe1tKYKuEg3IvuQxqnOinIgkdx8E7goQtv70XT3Ox_z9kaud5D_dCFSbA&s=10',
    ARRAY['RECIPES.TAGS.HOME_LEGENDS', 'RECIPES.TAGS.BREAD', 'RECIPES.TAGS.CONTAINS_GLUTEN', 'RECIPES.TAGS.CONTAINS_DAIRY', 'RECIPES.TAGS.CONTAINS_EGG'],
    ARRAY['no_egg', 'no_dairy', 'no_gluten', 'no_wheat'],
    '{
        "servings": 12,
        "prep_time_min": 65,
        "source_url": null,
        "source_label": "Home Legends — Aile Mutfağı",
        "source_note_tr": "Home Legends aile ve ev mutfağından, 4 bezeye ayrılıp aralarına margarin sürülerek katlanan, tepside mayalandırılan yumuşacık katmerli Saadet Hanım\u0027ın Poğaçası tarifi.",
        "source_note_en": "From the Home Legends family kitchen—Mrs. Saadet\u0027s flaky, layered homemade pogaca rolls folded with margarine, brushed with egg, and proofed in the tray before baking.",
        "ingredients": [
            {"item": "Yumurta (hamur için)", "item_en": "Eggs (for dough)", "amount": "2 adet", "amount_en": "2", "allergen_flag": "no_egg"},
            {"item": "Maya", "item_en": "Yeast", "amount": "1 paket", "amount_en": "1 packet", "allergen_flag": null},
            {"item": "Süt", "item_en": "Milk", "amount": "2 su bardağı", "amount_en": "2 cups", "allergen_flag": "no_dairy"},
            {"item": "Sıvı yağ", "item_en": "Vegetable oil", "amount": "1 çay bardağı", "amount_en": "1/2 cup (~100 ml)", "allergen_flag": null},
            {"item": "Toz şeker", "item_en": "Granulated sugar", "amount": "1 çay bardağı", "amount_en": "1/2 cup", "allergen_flag": null},
            {"item": "Su", "item_en": "Water", "amount": "1 çay bardağı", "amount_en": "1/2 cup (~100 ml)", "allergen_flag": null},
            {"item": "Tuz", "item_en": "Salt", "amount": "Yeterince", "amount_en": "To taste", "allergen_flag": null},
            {"item": "Un", "item_en": "All-purpose flour", "amount": "Aldığı kadar", "amount_en": "As needed for soft dough", "allergen_flag": "no_gluten"},
            {"item": "Margarin (aralarına sürmek için)", "item_en": "Margarine or butter (for layering)", "amount": "Yeterince (4 parçaya bölünür)", "amount_en": "Enough for 4 layers", "allergen_flag": "no_dairy"},
            {"item": "Yumurta (üzeri için)", "item_en": "Egg (for brushing on top)", "amount": "1 adet", "amount_en": "1", "allergen_flag": "no_egg"}
        ],
        "steps": [
            "Malzemeleri yoğurup hamuru hazırlayın ve 4 bezeye ayırın.",
            "Margarini de 4\u0027e bölün; bezeleri açıp yağ sürün, katlayın ve tekrar açın.",
            "Hamurları 12\u0027ye bölün, geniş yere koyup katlayın, üzerlerine yumurta sürün ve tepside mayalandırın; ardından önceden ısıtılmış 180°C fırında üzerleri kızarana kadar pişirin."
        ],
        "steps_en": [
            "Knead the dough ingredients together until smooth and divide into 4 equal dough balls.",
            "Divide the margarine into 4 portions; roll out each dough ball, spread margarine over it, fold, and roll out again.",
            "Cut the dough into 12 portions, fold into pogaca shapes, brush the tops with beaten egg, proof in the baking tray, and bake in a preheated 180°C oven until golden brown."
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
