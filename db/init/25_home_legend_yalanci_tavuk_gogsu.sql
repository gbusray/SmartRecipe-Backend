-- ============================================================================
-- PROJECT: SmartRecipeAssistant
-- FILE: 25_home_legend_yalanci_tavuk_gogsu.sql
-- DESCRIPTION: Adds "Yalancı Tavuk Göğsü" to the 'home_legends' category with
--              bilingual (TR + EN) ingredients, steps, and allergen flags
--              (brand names removed/standardized).
-- ============================================================================

INSERT INTO recipes (id, title_key, recipe_type, image_url, tag_keys, conflicting_allergens, base_recipe_json)
VALUES (
    'home_legend_yalanci_tavuk_gogsu_001',
    'RECIPES.HOME_YALANCI_TAVUK_GOGSU',
    'home_legends',
    '/images/recipes/yalanci-tavuk-gogsu.jpg',
    ARRAY['RECIPES.TAGS.HOME_LEGENDS', 'RECIPES.TAGS.DESSERT', 'RECIPES.TAGS.CONTAINS_GLUTEN', 'RECIPES.TAGS.CONTAINS_DAIRY'],
    ARRAY['no_gluten', 'no_wheat', 'no_dairy'],
    '{
        "servings": 10,
        "prep_time_min": 30,
        "source_url": null,
        "source_label": "Home Legends — Aile Mutfağı",
        "source_note_tr": "Home Legends aile ve ev mutfağından, kavrulmuş un ve sütle pişirilip mikserle çırpılarak ipeksi kıvam alan klasik Yalancı Tavuk Göğsü tarifi.",
        "source_note_en": "From the Home Legends family kitchen—classic Turkish Yalancı Tavuk Göğsü made by roasting flour in butter/margarine, simmering with milk, and whipping with a mixer for a silky texture.",
        "ingredients": [
            {"item": "Un", "item_en": "All-purpose flour", "amount": "2 çay bardağı", "amount_en": "1 cup (~120 g)", "allergen_flag": "no_gluten"},
            {"item": "Tereyağı veya margarin (yarım paket)", "item_en": "Butter or margarine (half packet)", "amount": "125 gr", "amount_en": "125 g", "allergen_flag": "no_dairy"},
            {"item": "Süt", "item_en": "Milk", "amount": "1000 gr (1 lt)", "amount_en": "1 liter", "allergen_flag": "no_dairy"},
            {"item": "Toz şeker", "item_en": "Granulated sugar", "amount": "2 çay bardağı", "amount_en": "1 cup (~180 g)", "allergen_flag": null}
        ],
        "steps": [
            "Unu, 125 gr tereyağı veya margarin ile orta ateşte kokusu çıkana kadar kavurun.",
            "1000 gr (1 lt) sütü yavaş yavaş ilave edip topaklanmaması için sürekli karıştırarak muhallebi kıvamına gelene kadar pişirin.",
            "2 çay bardağı toz şekeri ekleyip eriyene kadar karıştırın; ardından pürüzsüz ve sakız gibi bir kıvam alana kadar mikserle 4–5 dakika çırpın.",
            "Hafifçe ıslatılmış tepsiye döküp yayın; oda sıcaklığına gelip buzdolabında dinlendikten sonra dilimleyerek servis edin."
        ],
        "steps_en": [
            "Roast the flour with 125 g butter or margarine over medium heat until fragrant without browning.",
            "Gradually whisk in the 1 liter of milk and cook while stirring continuously until thickened like pudding.",
            "Stir in the granulated sugar until dissolved, then remove from heat and beat with a hand mixer for 4–5 minutes until silky and elastic.",
            "Pour evenly into a lightly dampened baking tray, let cool, chill in the refrigerator to set, slice, and serve."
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
