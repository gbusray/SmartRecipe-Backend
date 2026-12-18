-- ============================================================================
-- PROJECT: SmartRecipeAssistant
-- FILE: 15_granny_cikolatali_sofra_kremi.sql
-- DESCRIPTION: Adds Adeviye Çevik's handwritten "Çikolatalı Sofra Kremi" recipe
--              to the 'granny' category with exact verbatim notebook text
--              and structured classic recipe steps/ingredients.
-- ============================================================================

INSERT INTO recipes (id, title_key, recipe_type, image_url, tag_keys, conflicting_allergens, base_recipe_json)
VALUES (
    'granny_cikolatali_sofra_kremi_001',
    'RECIPES.CIKOLATALI_SOFRA_KREMI',
    'granny',
    '/images/recipes/cikolatali-sofra-kremi-adeviye.jpg',
    ARRAY['RECIPES.TAGS.GRANNY', 'RECIPES.TAGS.TRADITIONAL'],
    ARRAY['no_dairy', 'no_gluten', 'no_wheat', 'no_egg', 'no_hazelnut'],
    '{
        "servings": 6,
        "prep_time_min": 30,
        "image_position": "top",
        "images": [
            "/images/recipes/cikolatali-sofra-kremi-adeviye.jpg"
        ],
        "original_notebook_text": "ÇİKOLATALI SOFRA KREMİ\n\nMalzemesi:\n1 lt süt - 70 gr un - 300 gr toz şeker - 3 yumurta 100gr. Çikolata veya 50gr. kakao - 1 paket vanilya - fındık\n\nYapılışı:\nKüçük parçalara doğranmış çikolata 70gr. un 300gr. toz şeker vanilya ve yumurta sarıları bir tencerede telle karıştırılarak süt ilâve edilip ateşe konur karıştırmaya devam ederek pişirilir 3 yumurta akı yumurta tenceresinde çarpılarak kar haline getirilir pişen gramaya ilâve edilip bir taşımm kaynadıkdan sonra kâselere dökülür üzeri kıyılmış fındık veya pudra şekeri ile süslenir.",
        "ingredients": [
            {"item": "Süt", "item_en": "Milk", "amount": "1 lt", "amount_en": "1 liter", "allergen_flag": "no_dairy"},
            {"item": "Un", "item_en": "Wheat flour", "amount": "70 gr", "amount_en": "70 g", "allergen_flag": "no_gluten"},
            {"item": "Toz şeker", "item_en": "Granulated sugar", "amount": "300 gr", "amount_en": "300 g", "allergen_flag": null},
            {"item": "Yumurta (akları ve sarıları ayrılacak)", "item_en": "Eggs (whites and yolks separated)", "amount": "3 adet", "amount_en": "3", "allergen_flag": "no_egg"},
            {"item": "Çikolata (veya 50 gr kakao)", "item_en": "Chocolate (or 50 g cocoa powder)", "amount": "100 gr", "amount_en": "100 g", "allergen_flag": "no_dairy"},
            {"item": "Vanilya", "item_en": "Vanilla sugar", "amount": "1 paket", "amount_en": "1 packet", "allergen_flag": null},
            {"item": "Fındık (süsleme/kıyılmış)", "item_en": "Chopped hazelnuts (for garnish)", "amount": "Süsleme için", "amount_en": "For garnish", "allergen_flag": "no_hazelnut"},
            {"item": "Pudra şekeri (üzeri için)", "item_en": "Powdered sugar (for topping)", "amount": "Üzeri için", "amount_en": "For topping", "allergen_flag": null}
        ],
        "steps": [
            "Küçük parçalara doğranmış çikolata, 70 gr un, 300 gr toz şeker, vanilya ve yumurta sarılarını bir tencerede tel çırpıcıyla karıştırın.",
            "Sütü azar azar ilave edip ocağa alın ve sürekli karıştırarak kıvam alana kadar pişirin.",
            "Yumurta aklarını ayrı bir kapta kar haline gelene kadar çırpın.",
            "Pişen kremaya köpük halindeki yumurta aklarını ekleyin, kaynatmadan bir tur daha karıştırıp kaselere paylaştırın.",
            "Üzerini kıyılmış fındık veya pudra şekeriyle süsleyin."
        ],
        "steps_en": [
            "In a saucepan, whisk together the chopped chocolate, 70 g flour, 300 g granulated sugar, vanilla, and egg yolks.",
            "Gradually pour in the milk, place over heat, and cook while stirring continuously until thickened.",
            "In a separate bowl, beat the egg whites until stiff peaks form.",
            "Fold the whipped egg whites into the cooked chocolate cream, stir once more without boiling, and ladle into serving bowls.",
            "Garnish with chopped hazelnuts or powdered sugar before serving."
        ],
        "source_note_tr": "Adeviye Çevik’in (büyükanneannemin) el yazısı tarif defterinden aslı korunarak aktarılmıştır.",
        "source_note_en": "Preserved verbatim from great-grandma Adeviye Çevik’s handwritten recipe notebook."
    }'::jsonb
)
ON CONFLICT (id) DO UPDATE SET
    title_key = EXCLUDED.title_key,
    recipe_type = EXCLUDED.recipe_type,
    image_url = EXCLUDED.image_url,
    tag_keys = EXCLUDED.tag_keys,
    conflicting_allergens = EXCLUDED.conflicting_allergens,
    base_recipe_json = EXCLUDED.base_recipe_json;
