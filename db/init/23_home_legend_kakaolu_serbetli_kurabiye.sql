-- ============================================================================
-- PROJECT: SmartRecipeAssistant
-- FILE: 23_home_legend_kakaolu_serbetli_kurabiye.sql
-- DESCRIPTION: Adds "Kakaolu Şerbetli Kurabiye" to the 'home_legends' category
--              with bilingual (TR + EN) ingredients, steps, and allergen flags.
-- ============================================================================

INSERT INTO recipes (id, title_key, recipe_type, image_url, tag_keys, conflicting_allergens, base_recipe_json)
VALUES (
    'home_legend_kakaolu_serbetli_kurabiye_001',
    'RECIPES.HOME_KAKAOLU_SERBETLI_KURABIYE',
    'home_legends',
    '/images/recipes/kakaolu-serbetli-kurabiye.jpg',
    ARRAY['RECIPES.TAGS.HOME_LEGENDS', 'RECIPES.TAGS.DESSERT', 'RECIPES.TAGS.CONTAINS_GLUTEN', 'RECIPES.TAGS.CONTAINS_DAIRY', 'RECIPES.TAGS.CONTAINS_EGG'],
    ARRAY['no_egg', 'dairy_free', 'gluten_free', 'no_coconut'],
    '{
        "servings": 20,
        "prep_time_min": 45,
        "source_url": null,
        "source_label": "Home Legends — Aile Mutfağı",
        "source_note_tr": "Home Legends aile ve ev mutfağından, şerbete batırılıp Hindistan cevizine bulanan kakaolu şerbetli kurabiye. (Sayfa kenarındaki kestirme notu: 5 su bardağı toz şeker, 5 su bardağı su, 1/2 limon suyu — defterde ayrı bir kıvam/şerbet ölçü notu olarak yer almaktadır.)",
        "source_note_en": "From the Home Legends family kitchen—syrup-dipped cocoa cookies coated in shredded coconut. (Margin note on the page: 5 cups sugar, 5 cups water, juice of 1/2 lemon recorded separately as a syrup/consistency reference.)",
        "ingredients": [
            {"item": "Yumurta", "item_en": "Eggs", "amount": "3 adet", "amount_en": "3", "allergen_flag": "no_egg"},
            {"item": "Toz şeker (hamur için)", "item_en": "Granulated sugar (for dough)", "amount": "1 çay bardağı", "amount_en": "1/2 cup", "allergen_flag": null},
            {"item": "Margarin", "item_en": "Margarine or butter", "amount": "1 paket (250 gr)", "amount_en": "1 packet (250 g)", "allergen_flag": "dairy_free"},
            {"item": "Kakao", "item_en": "Cocoa powder", "amount": "2 yemek kaşığı", "amount_en": "2 tbsp", "allergen_flag": null},
            {"item": "Kabartma tozu", "item_en": "Baking powder", "amount": "1 paket", "amount_en": "1 packet (~10 g)", "allergen_flag": null},
            {"item": "Un", "item_en": "All-purpose flour", "amount": "Aldığı kadar", "amount_en": "As needed for soft dough", "allergen_flag": "gluten_free"},
            {"item": "Su (şerbet için)", "item_en": "Water (for syrup)", "amount": "1 su bardağı", "amount_en": "1 cup", "allergen_flag": null},
            {"item": "Toz şeker (şerbet için)", "item_en": "Granulated sugar (for syrup)", "amount": "1,5 su bardağı", "amount_en": "1.5 cups", "allergen_flag": null},
            {"item": "Hindistan cevizi (kaplama için)", "item_en": "Shredded coconut (for coating)", "amount": "Yeterince", "amount_en": "For coating", "allergen_flag": "no_coconut"}
        ],
        "steps": [
            "Yumurta, toz şeker, margarin, kakao, kabartma tozu ve aldığı kadar unla yumuşak bir hamur yoğurun.",
            "Hamura şekil verip önceden ısıtılmış 180°C fırında pişirin.",
            "Su ve toz şekerle şerbeti hazırlayın; pişen kurabiyeleri şerbete batırıp ardından Hindistan cevizine bulayarak servis edin."
        ],
        "steps_en": [
            "Knead the eggs, sugar, softened margarine, cocoa powder, baking powder, and enough flour to form a soft, pliable dough.",
            "Shape into cookies, place on a baking tray, and bake in a preheated 180°C oven until baked through.",
            "Prepare the syrup with water and sugar; dip the baked cookies into the syrup, roll in shredded coconut, and serve."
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
