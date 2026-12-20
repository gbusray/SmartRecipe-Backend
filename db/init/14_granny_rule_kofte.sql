-- ============================================================================
-- PROJECT: SmartRecipeAssistant
-- FILE: 14_granny_rule_kofte.sql
-- DESCRIPTION: Adds Adeviye Çevik's handwritten "Rüle Köfte" recipe
--              to the 'granny' category with exact verbatim notebook text
--              and structured classic recipe steps/ingredients.
-- ============================================================================

INSERT INTO recipes (id, title_key, recipe_type, image_url, tag_keys, conflicting_allergens, base_recipe_json)
VALUES (
    'granny_rule_kofte_001',
    'RECIPES.RULE_KOFTE',
    'granny',
    '/images/recipes/rule-kofte-adeviye.jpg',
    ARRAY['RECIPES.TAGS.GRANNY', 'RECIPES.TAGS.TRADITIONAL'],
    ARRAY['no_egg', 'gluten_free', 'dairy_free', 'no_red_meat', 'no_pepper'],
    '{
        "servings": 8,
        "prep_time_min": 75,
        "image_position": "top",
        "images": [
            "/images/recipes/rule-kofte-adeviye.jpg"
        ],
        "original_notebook_text": "RÜLE KÖFTE\n\nMalzeme:\n1,5 kg koyun kıyması - 50gr sadeyağ - 100gr ekmek içi - 6 yumurta - tuz - karabiber - 150 gr havuç - yarım kg patates - 250 gr yağ.\n\nYapılışı:\n100gr ekmek içi su ile ıslatarak sıkıştırılır ve kıymaya atılır beraber makineden çekilir veya elle iyice yuğrulur tuz karabiber 2 bütün yumurta ve bir sarısı ilâve edilip hepsi birden tekrar yuğrulur et tahtası üzerinde uzatılarak yuvarlanır sonra ortası açılır bu boşluğa 2 katı pişmiş yumurta haşlanmış havuçdan yerleştirilir üstü etle tamamen kapatılır 50gr sadeyağla fırına konur ara sıra bir kaşıkla yağ üzerine konur. iyice piştikden sonra 2 şer cm lik dilimlere kesilir. yanına kızarmış patates konur yağlı suyundanda salça yapılarak üzerine gezdirilir.",
        "ingredients": [
            {"item": "Koyun kıyması", "item_en": "Ground lamb", "amount": "1,5 kg", "amount_en": "1.5 kg", "allergen_flag": "no_red_meat"},
            {"item": "Ekmek içi", "item_en": "Bread crumbs (interior)", "amount": "100 gr", "amount_en": "100 g", "allergen_flag": "gluten_free"},
            {"item": "Yumurta (2\u0027si bütün, 1\u0027inin sarısı iç harca; kalanlar haşlama/iç dolgu için)", "item_en": "Eggs (2 whole + 1 yolk for mixture; rest boiled for filling)", "amount": "6 adet", "amount_en": "6", "allergen_flag": "no_egg"},
            {"item": "Havuç", "item_en": "Carrot", "amount": "150 gr", "amount_en": "150 g", "allergen_flag": null},
            {"item": "Patates", "item_en": "Potatoes", "amount": "250 gr", "amount_en": "250 g", "allergen_flag": null},
            {"item": "Sade yağ (50 gr iç/harç, 50 gr fırın/üzeri için)", "item_en": "Clarified butter / Ghee (50 g mixture, 50 g baking)", "amount": "100 gr", "amount_en": "100 g", "allergen_flag": "dairy_free"},
            {"item": "Tuz", "item_en": "Salt", "amount": "Yeterince", "amount_en": "To taste", "allergen_flag": null},
            {"item": "Karabiber", "item_en": "Black pepper", "amount": "Yeterince", "amount_en": "To taste", "allergen_flag": "no_pepper"},
            {"item": "Su (ekmek içini ıslatmak ve pişirme suyu için)", "item_en": "Water (for soaking bread and roasting pan)", "amount": "Yeterince", "amount_en": "As needed", "allergen_flag": null}
        ],
        "steps": [
            "Ekmek içini suyla ıslatıp sıkarak ufalayın ve kıymayla birlikte makineden çekin.",
            "Tuz, karabiber, 2 bütün yumurta ve 1 yumurta sarısı ekleyip iyice yoğurun.",
            "Harcı tahta üzerinde uzatarak açın; ortasına haşlanmış havuç ve bütün haşlanmış yumurtaları yerleştirip etle tamamen kapatarak rulo şekli verin.",
            "Üzerine 50 gr sade yağ ekleyip fırına verin; ara sıra bir kaşıkla yağından üzerine gezdirin.",
            "Piştikten sonra 2\u0027şer cm kalınlığında dilimleyin; yanına kızarmış patates koyun, yağlı suyundan da salça yaparak üzerine gezdirerek servis edin."
        ],
        "steps_en": [
            "Soak the bread interior in water, squeeze dry, crumble it, and grind together with the ground lamb.",
            "Add salt, black pepper, 2 whole eggs, and 1 egg yolk, and knead thoroughly.",
            "Shape the mixture into an elongated roll on a board, open a hollow along the center, place boiled carrots and whole hard-boiled eggs inside, and seal completely with the meat.",
            "Top with 50 g clarified butter and bake in the oven, occasionally basting the meatloaf with the pan drippings.",
            "Once baked, slice into 2 cm rounds; serve alongside fried potatoes and drizzle with a tomato-paste sauce made from the rich pan drippings."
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
