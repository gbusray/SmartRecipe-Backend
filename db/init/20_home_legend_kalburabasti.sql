-- ============================================================================
-- PROJECT: SmartRecipeAssistant
-- FILE: 20_home_legend_kalburabasti.sql
-- DESCRIPTION: Adds "Kalburabastı (Emine Yenge)" to the 'home_legends' category
--              with bilingual (TR + EN) ingredients, steps, and allergen flags.
-- ============================================================================

INSERT INTO recipes (id, title_key, recipe_type, image_url, tag_keys, conflicting_allergens, base_recipe_json)
VALUES (
    'home_legend_kalburabasti_001',
    'RECIPES.HOME_KALBURABASTI',
    'home_legends',
    'https://www.trakyagezi.com/wp-content/uploads/2016/08/KalburaBastıTatlısı.jpg',
    ARRAY['RECIPES.TAGS.HOME_LEGENDS', 'RECIPES.TAGS.DESSERT', 'RECIPES.TAGS.CONTAINS_GLUTEN', 'RECIPES.TAGS.CONTAINS_DAIRY'],
    ARRAY['no_gluten', 'no_wheat', 'no_dairy', 'no_walnut'],
    '{
        "servings": 16,
        "prep_time_min": 60,
        "source_url": null,
        "source_label": "Home Legends — Aile Mutfağı",
        "source_note_tr": "Home Legends aile ve ev mutfağından, Emine Yenge\u0027nin ceviz dolgulu, tam kıvamında kıyır kıyır Kalburabastı tarifi.",
        "source_note_en": "From the Home Legends family kitchen—Aunt Emine\u0027s beloved walnut-filled, crisp-yet-syrupy Kalburabastı pastry recipe.",
        "ingredients": [
            {"item": "Un (hamur için)", "item_en": "All-purpose flour (for dough)", "amount": "6 su bardağı", "amount_en": "6 cups", "allergen_flag": "no_gluten"},
            {"item": "Sıvı yağ (hamur için)", "item_en": "Vegetable oil (for dough)", "amount": "2 su bardağı", "amount_en": "2 cups", "allergen_flag": null},
            {"item": "Süt (hamur için)", "item_en": "Milk (for dough)", "amount": "1 su bardağı", "amount_en": "1 cup", "allergen_flag": "no_dairy"},
            {"item": "İrmik (hamur için)", "item_en": "Semolina (for dough)", "amount": "3 yemek kaşığı", "amount_en": "3 tbsp", "allergen_flag": "no_gluten"},
            {"item": "Kabartma tozu (hamur için)", "item_en": "Baking powder (for dough)", "amount": "2 paket", "amount_en": "2 packets (~20 g)", "allergen_flag": null},
            {"item": "Ceviz içi (iri kırılmış veya dövülmüş)", "item_en": "Walnut kernels (coarsely chopped)", "amount": "Yarım su bardağı", "amount_en": "1/2 cup", "allergen_flag": "no_walnut"},
            {"item": "Vanilya (hamur için)", "item_en": "Vanilla sugar (for dough)", "amount": "1 paket", "amount_en": "1 packet", "allergen_flag": null},
            {"item": "Tuz (hamur için)", "item_en": "Salt (for dough)", "amount": "1 çay kaşığı", "amount_en": "1 tsp", "allergen_flag": null},
            {"item": "Toz şeker (şerbet için)", "item_en": "Granulated sugar (for syrup)", "amount": "4 su bardağı", "amount_en": "4 cups", "allergen_flag": null},
            {"item": "Su (şerbet için)", "item_en": "Water (for syrup)", "amount": "3 su bardağı", "amount_en": "3 cups", "allergen_flag": null},
            {"item": "Limon suyu (şerbet için, isteğe bağlı)", "item_en": "Lemon juice (for syrup, optional)", "amount": "Birkaç damla", "amount_en": "A few drops", "allergen_flag": null}
        ],
        "steps": [
            "Şerbeti hazırlayın: Şeker ve suyu tencereye alıp karıştırarak kaynatın; kaynamaya başlayınca istenirse birkaç damla limon suyu ekleyip birkaç dakika daha kaynatın ve ocaktan alıp ılık/soğumaya yakın kıvama getirin.",
            "Hamuru yoğurun: Derin bir kapta sıvı yağ, süt, irmik, tuz ve vanilyayı karıştırın. Kontrollü olarak un ve kabartma tozunu ekleyip ele yapışmayan, yumuşak ama şekil alabilen bir hamur yoğurun.",
            "Şekillendirin: Hamurdan cevizden biraz büyük parçalar koparıp avuç içinde yuvarlayın. Rendenin ince tarafı, kalbur veya desenli bir süzgecin üzerine bastırarak açın; ortasına kırılmış ceviz içi koyup kenarlarını ortada birleştirerek kapatın ve ters çevirip yağlı kâğıt serili/yağlanmış tepsiye dizin.",
            "Pişirin: Önceden ısıtılmış 180°C fırında üzerleri güzelce kızarana kadar (yaklaşık 30–35 dakika) pişirin.",
            "Şerbetleyin: Fırından çıkan soğuk tatlının üzerine ılık/sıcak şerbeti kepçeyle gezdirin. Şerbeti tamamen çekip dinlendikten sonra servis edin."
        ],
        "steps_en": [
            "Prepare the syrup: Combine sugar and water in a saucepan, stir, and bring to a boil; once boiling, add a few drops of lemon juice if desired, boil for a few more minutes, and remove from heat to cool until lukewarm.",
            "Knead the dough: In a large bowl, mix vegetable oil, milk, semolina, salt, and vanilla. Gradually add flour and baking powder, kneading into a soft, non-sticky, pliable dough.",
            "Shape: Pinch off pieces slightly larger than a walnut, roll into balls, and press each onto a fine grater, sieve, or textured board to flatten; place chopped walnuts in the center, pinch edges together to seal, invert, and arrange seam-side down on a baking tray.",
            "Bake: Bake in a preheated 180°C oven for about 30–35 minutes until nicely golden brown.",
            "Soak with syrup: Ladle the warm syrup over the cooled pastries (or vice versa per consistency), let rest until completely absorbed, and serve."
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
