-- ============================================================================
-- PROJECT: SmartRecipeAssistant
-- FILE: 13_granny_cerkez_tavugu.sql
-- DESCRIPTION: Adds Adeviye Çevik's handwritten "Çerkez Tavuğu" recipe
--              to the 'granny' category with exact verbatim notebook text
--              and structured classic recipe steps/ingredients.
-- ============================================================================

INSERT INTO recipes (id, title_key, recipe_type, image_url, tag_keys, conflicting_allergens, base_recipe_json)
VALUES (
    'granny_cerkez_tavugu_001',
    'RECIPES.CERKEZ_TAVUGU',
    'granny',
    '/images/recipes/cerkez-tavugu-adeviye.jpg',
    ARRAY['RECIPES.TAGS.GRANNY', 'RECIPES.TAGS.TRADITIONAL'],
    ARRAY['no_walnut', 'gluten_free', 'no_poultry', 'no_pepper'],
    '{
        "servings": 6,
        "prep_time_min": 60,
        "image_position": "top",
        "images": [
            "/images/recipes/cerkez-tavugu-adeviye.jpg"
        ],
        "original_notebook_text": "ÇERKEZ TAVUĞU\n\nMalzeme:\nbir tavuk\n300 gr. ceviz içi - 250 gr. bayat ekmek içi - 2 kahve kaşığı kırmızı biber - tuz - karabiber - maydanoz.\n\nYapılışı:\nTemizlenmiş ve yıkanmış tavuk üzerine çıkacak kadar su ile pişirilir soğudukdan sonra etleri kemiklerinden ayrılır üzerine tuz karabiber serpilir. Ceviz et makinesinden bir defa çekilir yumurta büyüklüğündeki bayat ekmek ıslatılıp cevize batırılır kırmızı biberde konduktan sonra 2-3 defa daha çekilir sızan yağları bir tabağa alınır kalan ekmek içi\u0027de ilave edilip cevize ilave edilip 4-5 defa çekilir. soğutulmuş tavuk suyu ilave edilerek karışmış yoğurt kıvamına gelince tabağa konan etlerin üzerine yayılarak dökülür. üzeri ceviz yağı ve maydanoz ile süslenir.",
        "ingredients": [
            {"item": "Tavuk", "item_en": "Whole Chicken", "amount": "1 adet", "amount_en": "1 whole", "allergen_flag": "no_poultry"},
            {"item": "Ceviz içi", "item_en": "Walnut kernels", "amount": "300 gr", "amount_en": "300 g", "allergen_flag": "no_walnut"},
            {"item": "Bayat ekmek içi", "item_en": "Stale bread crumbs (interior)", "amount": "250 gr", "amount_en": "250 g", "allergen_flag": "gluten_free"},
            {"item": "Kırmızı biber", "item_en": "Paprika / Red pepper", "amount": "2 kahve kaşığı", "amount_en": "2 tsp", "allergen_flag": "no_pepper"},
            {"item": "Tuz", "item_en": "Salt", "amount": "Yeterince", "amount_en": "To taste", "allergen_flag": null},
            {"item": "Karabiber", "item_en": "Black pepper", "amount": "Yeterince", "amount_en": "To taste", "allergen_flag": "no_pepper"},
            {"item": "Maydanoz", "item_en": "Parsley", "amount": "Süslemek için", "amount_en": "For garnish", "allergen_flag": null},
            {"item": "Su (tavuğu haşlamak için)", "item_en": "Water (for boiling the chicken)", "amount": "Üzerini çıkacak kadar", "amount_en": "Enough to cover", "allergen_flag": null}
        ],
        "steps": [
            "Temizlenip yıkanmış tavuk, üzerini çıkacak kadar su ile haşlanır; soğuduktan sonra etleri kemiklerinden ayrılır ve üzerine tuz ile karabiber serpilir.",
            "Ceviz et makinesinden bir defa çekilir; yumurta büyüklüğündeki bayat ekmek ıslatılıp cevize batırılır.",
            "Kırmızı biber de eklenip (ezilerek/döndürülerek) geçirildikten sonra 2–3 defa daha çekilir; sızan yağ bir tabağa alınır.",
            "Kalan ekmek içi de cevize eklenip 4–5 defa çekilir.",
            "Soğutulmuş tavuk suyu azar azar ilave edilerek karışım yoğurt kıvamına getirilir.",
            "Servis tabağına konan tavuk etlerinin üzerine yayılarak dökülür; üzeri ceviz yağı ve maydanoz ile süslenir."
        ],
        "steps_en": [
            "Boil the cleaned and washed chicken in enough water to cover it; once cooled, shred the meat off the bones and season with salt and black pepper.",
            "Grind the walnuts once through a meat grinder; soak a piece of stale bread about the size of an egg and dip it into the ground walnuts.",
            "Add the paprika/red pepper and grind together 2–3 more times, collecting the released walnut oil onto a plate.",
            "Add the remaining stale bread interior to the walnuts and grind 4–5 more times.",
            "Gradually stir in cooled chicken broth until the mixture reaches a smooth yogurt-like consistency.",
            "Spread evenly over the shredded chicken on a serving platter and garnish with the reserved walnut oil and parsley."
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
