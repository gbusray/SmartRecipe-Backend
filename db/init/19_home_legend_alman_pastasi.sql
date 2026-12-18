-- ============================================================================
-- PROJECT: SmartRecipeAssistant
-- FILE: 19_home_legend_alman_pastasi.sql
-- DESCRIPTION: Adds "Alman Pastası" to the 'home_legends' category with
--              bilingual (TR + EN) ingredients, steps, and allergen flags.
-- ============================================================================

INSERT INTO recipes (id, title_key, recipe_type, image_url, tag_keys, conflicting_allergens, base_recipe_json)
VALUES (
    'home_legend_alman_pastasi_001',
    'RECIPES.HOME_ALMAN_PASTASI',
    'home_legends',
    'https://images.unsplash.com/photo-1587314168485-3236d6710814?auto=format&fit=crop&q=80&w=800',
    ARRAY['RECIPES.TAGS.HOME_LEGENDS', 'RECIPES.TAGS.DESSERT', 'RECIPES.TAGS.CONTAINS_GLUTEN', 'RECIPES.TAGS.CONTAINS_DAIRY', 'RECIPES.TAGS.CONTAINS_EGG'],
    ARRAY['no_gluten', 'no_wheat', 'no_dairy', 'no_egg'],
    '{
        "servings": 10,
        "prep_time_min": 60,
        "source_url": null,
        "source_label": "Home Legends — Aile Mutfağı",
        "source_note_tr": "Home Legends aile ve ev mutfağından, nişastalı yumuşacık pandispanyası, limon rendeli kreması ve pudra şekeri kaplamasıyla klasik ev yapımı Alman Pastası tarifi.",
        "source_note_en": "From the Home Legends family kitchen—a classic homemade Turkish Alman Pastası featuring a fluffy starch-enriched sponge cake, lemon-zested pastry cream, and powdered sugar dusting.",
        "ingredients": [
            {"item": "Yumurta (pandispanya için)", "item_en": "Eggs (for sponge cake)", "amount": "4 adet", "amount_en": "4", "allergen_flag": "no_egg"},
            {"item": "Toz şeker (pandispanya için)", "item_en": "Granulated sugar (for sponge cake)", "amount": "1 su bardağı", "amount_en": "1 cup", "allergen_flag": null},
            {"item": "Un (pandispanya için)", "item_en": "All-purpose flour (for sponge cake)", "amount": "1 su bardağı", "amount_en": "1 cup", "allergen_flag": "no_gluten"},
            {"item": "Nişasta (pandispanya için)", "item_en": "Cornstarch / Starch (for sponge cake)", "amount": "1 su bardağı", "amount_en": "1 cup", "allergen_flag": null},
            {"item": "Kabartma tozu (isteğe bağlı, pandispanya için)", "item_en": "Baking powder (optional, for sponge cake)", "amount": "1 paket", "amount_en": "1 packet (~10 g)", "allergen_flag": null},
            {"item": "Vanilya (isteğe bağlı, pandispanya için)", "item_en": "Vanilla sugar (optional, for sponge cake)", "amount": "1 paket", "amount_en": "1 packet", "allergen_flag": null},
            {"item": "Süt (krema için)", "item_en": "Milk (for pastry cream)", "amount": "500 ml (yarım litre)", "amount_en": "500 ml", "allergen_flag": "no_dairy"},
            {"item": "Un (krema için)", "item_en": "Flour (for pastry cream)", "amount": "3 yemek kaşığı", "amount_en": "3 tbsp", "allergen_flag": "no_gluten"},
            {"item": "Toz şeker (krema için)", "item_en": "Granulated sugar (for pastry cream)", "amount": "2 yemek kaşığı", "amount_en": "2 tbsp", "allergen_flag": null},
            {"item": "Yumurta sarısı (krema için)", "item_en": "Egg yolk (for pastry cream)", "amount": "1 adet", "amount_en": "1", "allergen_flag": "no_egg"},
            {"item": "Yağ / Tereyağı veya margarin (krema için, 1 paket)", "item_en": "Butter or margarine (for pastry cream)", "amount": "125 gr", "amount_en": "125 g", "allergen_flag": "no_dairy"},
            {"item": "Limon rendesi (krema için)", "item_en": "Lemon zest (for pastry cream)", "amount": "1 adet", "amount_en": "Zest of 1 lemon", "allergen_flag": null},
            {"item": "Pudra şekeri (üzeri için, isteğe bağlı)", "item_en": "Powdered sugar (for dusting, optional)", "amount": "Üzeri için", "amount_en": "For dusting", "allergen_flag": null}
        ],
        "steps": [
            "Kremayı hazırlayın: Süt, un, toz şeker ve yumurta sarısını tencerede karıştırıp orta ateşte koyulaşana kadar pişirin. Ocaktan alınca limon rendesini ve 125 gr yağı ekleyip pürüzsüz olana kadar çırpın; üzeri kabuk bağlamaması için streç filmle temas edecek şekilde kapatıp soğumaya bırakın.",
            "Pandispanyayı çırpın: Yumurta ve toz şekeri rengi açılıp köpük köpük olana kadar çırpın. Nişasta ve unu (varsa kabartma tozu ve vanilyayı) eleyerek ekleyin, söndürmeden spatula ile alttan üste toparlayın.",
            "Pişirin: Yağlanmış veya yağlı kâğıt serilmiş kelepçeli kalıba/tepsiye döküp önceden ısıtılmış 170–180°C fırında kürdan temiz çıkana kadar pişirin. Fırından çıkarıp tamamen soğutun.",
            "Birleştirin: Soğuyan keki ortadan ikiye kesin. Alt katına soğumuş kremayı yayın, üst katı kapatın ve isteğe bağlı olarak bolca pudra şekeri serpip dilimleyerek servis edin."
        ],
        "steps_en": [
            "Prepare the cream: Whisk milk, flour, sugar, and egg yolk in a saucepan and cook over medium heat until thickened. Remove from heat, add lemon zest and 125 g butter/margarine, whisk until smooth, cover directly with plastic wrap to prevent a skin, and let cool completely.",
            "Beat the sponge batter: Whip eggs and sugar until pale, thick, and foamy. Sift in the starch and flour (plus baking powder and vanilla if using), and gently fold from bottom to top with a spatula without deflating.",
            "Bake: Pour into a greased or parchment-lined springform pan or baking tray and bake in a preheated 170–180°C oven until a toothpick comes out clean. Cool completely.",
            "Assemble: Slice the cooled cake horizontally into two layers. Spread the cooled lemon cream over the bottom layer, place the top layer back on, generously dust with powdered sugar if desired, slice, and serve."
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
