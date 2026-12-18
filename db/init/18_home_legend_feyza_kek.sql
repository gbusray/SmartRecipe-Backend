-- ============================================================================
-- PROJECT: SmartRecipeAssistant
-- FILE: 18_home_legend_feyza_kek.sql
-- DESCRIPTION: Adds "Feyza'nın Kek" to the 'home_legends' category with
--              bilingual (TR + EN) ingredients, steps, and allergen flags.
-- ============================================================================

INSERT INTO recipes (id, title_key, recipe_type, image_url, tag_keys, conflicting_allergens, base_recipe_json)
VALUES (
    'home_legend_feyzanin_keki_001',
    'RECIPES.HOME_FEYZA_KEK',
    'home_legends',
    '/images/recipes/feyza-kek.jpg',
    ARRAY['RECIPES.TAGS.HOME_LEGENDS', 'RECIPES.TAGS.DESSERT', 'RECIPES.TAGS.CONTAINS_GLUTEN', 'RECIPES.TAGS.CONTAINS_DAIRY', 'RECIPES.TAGS.CONTAINS_EGG'],
    ARRAY['gluten_free', 'dairy_free', 'no_egg'],
    '{
        "servings": 12,
        "prep_time_min": 50,
        "source_url": null,
        "source_label": "Home Legends — Aile Mutfağı",
        "source_note_tr": "Home Legends aile ve ev mutfağından, kakaolu suyla ıslatılan, üzeri krem şanti ve çikolata soslu klasik Feyza\u0027nın Keki tarifi.",
        "source_note_en": "From the Home Legends family kitchen—Feyza\u0027s beloved cocoa cake soaked with cocoa water and finished with whipped cream and chocolate sauce.",
        "ingredients": [
            {"item": "Yumurta (kek için)", "item_en": "Eggs (for cake)", "amount": "4 adet", "amount_en": "4", "allergen_flag": "no_egg"},
            {"item": "Toz şeker (kek için)", "item_en": "Granulated sugar (for cake)", "amount": "1,5 su bardağı", "amount_en": "1.5 cups", "allergen_flag": null},
            {"item": "Sıvı yağ (kek için)", "item_en": "Vegetable oil (for cake)", "amount": "1 su bardağından biraz az", "amount_en": "Slightly less than 1 cup", "allergen_flag": null},
            {"item": "Kakao (kek için)", "item_en": "Cocoa powder (for cake)", "amount": "3 yemek kaşığı", "amount_en": "3 tbsp", "allergen_flag": null},
            {"item": "Un (kek için)", "item_en": "All-purpose flour (for cake)", "amount": "1,5 su bardağı", "amount_en": "1.5 cups", "allergen_flag": "gluten_free"},
            {"item": "Kabartma tozu (kek için)", "item_en": "Baking powder (for cake)", "amount": "1,5 paket", "amount_en": "1.5 packets (~15 g)", "allergen_flag": null},
            {"item": "Su (ıslatma karışımı için)", "item_en": "Water (for soaking mixture)", "amount": "2 su bardağı", "amount_en": "2 cups", "allergen_flag": null},
            {"item": "Kakao (ıslatma karışımı için)", "item_en": "Cocoa powder (for soaking mixture)", "amount": "1,5 yemek kaşığı", "amount_en": "1.5 tbsp", "allergen_flag": null},
            {"item": "Çikolata sosu (üzeri için)", "item_en": "Chocolate sauce mix (for topping)", "amount": "1 paket", "amount_en": "1 packet", "allergen_flag": "dairy_free"},
            {"item": "Krem şanti (üzeri için)", "item_en": "Whipped cream powder (for topping)", "amount": "1 paket", "amount_en": "1 packet", "allergen_flag": "dairy_free"},
            {"item": "Süt (üzeri için, paket tarifine göre paylaştırılır)", "item_en": "Milk (for topping, divided per package instructions)", "amount": "2,5 su bardağı", "amount_en": "2.5 cups", "allergen_flag": "dairy_free"}
        ],
        "steps": [
            "Fırını önceden ısıtıp tepsiyi veya kalıbı yağlayın.",
            "Yumurta ve toz şekeri köpürüp rengi açılana kadar çırpın; sıvı yağı ekleyip karıştırın.",
            "Elenmiş un, kakao ve kabartma tozunu ekleyip homojen bir harç elde edene kadar spatula veya mikserle toparlayın ve kaba döküp pişirin.",
            "Islatma karışımı için 2 su bardağı su ile 1,5 yemek kaşığı kakaoyu pürüzsüz olana kadar çırpın (istenirse ocakta bir taşım ısıtılıp ılıtılabilir).",
            "Kek ılıyınca üzerine kakaolu su karışımını yavaşça gezdirerek çekmesini sağlayın.",
            "Keki tamamen soğuttuktan sonra sütle hazırladığınız krem şantiyi yayın, üzerine soğutulmuş çikolata sosunu döküp dinlendirerek servis edin."
        ],
        "steps_en": [
            "Preheat the oven and grease your baking pan or cake dish.",
            "Beat the eggs and granulated sugar until frothy and pale, then add the vegetable oil and mix.",
            "Add the sifted flour, cocoa powder, and baking powder; fold or mix until smooth, pour into the pan, and bake until done.",
            "For the soaking mixture, whisk 2 cups of water with 1.5 tbsp cocoa powder until smooth (optionally warm briefly on the stove and let cool slightly).",
            "Once the cake is lukewarm, slowly pour the cocoa water mixture evenly over the cake so it absorbs well.",
            "After the cake has cooled completely, spread the milk-whipped cream over the top, pour the cooled chocolate sauce on top, chill to set, and serve."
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
