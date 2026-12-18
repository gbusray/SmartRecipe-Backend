-- ============================================================================
-- PROJECT: SmartRecipeAssistant
-- FILE: 12_granny_mayones.sql
-- DESCRIPTION: Adds Adeviye Çevik's handwritten "Mayones" recipe
--              to the 'granny' category with exact verbatim notebook text
--              and structured classic recipe steps/ingredients.
-- ============================================================================

INSERT INTO recipes (id, title_key, recipe_type, image_url, tag_keys, conflicting_allergens, base_recipe_json)
VALUES (
    'granny_mayones_001',
    'RECIPES.MAYONES',
    'granny',
    '/images/recipes/mayones-adeviye.jpg',
    ARRAY['RECIPES.TAGS.GRANNY', 'RECIPES.TAGS.TRADITIONAL'],
    ARRAY['no_egg', 'no_mustard_seed', 'no_sesame'],
    '{
        "servings": 6,
        "prep_time_min": 20,
        "image_position": "top",
        "images": [
            "/images/recipes/mayones-adeviye.jpg"
        ],
        "original_notebook_text": "Mayones:\n2 yumurta sarısı\n2 limon\nbir kahve kaşığı toz hardal\ntuz - bir çorba kaşığı kaynar su - 500 gr yarım lt susam veya\nasitsiz zeytinyağı.\n\nYapılışı:\nPorselen bir kâseye 2 yumurta sonra tuz hardal konur telle bir iki defa karıştırılır kaynar su ilâve edilir daima aynı tarafa karıştırılarak damla damla zeytinyağı içirilir 2 limon sıkılır bozulursa bir yumurta ile tekrar edilip tutunca diğeri ilâve edilir.",
        "ingredients": [
            {"item": "Yumurta sarısı", "item_en": "Egg yolk", "amount": "2 adet", "amount_en": "2", "allergen_flag": "no_egg"},
            {"item": "Limon", "item_en": "Lemon", "amount": "2 adet", "amount_en": "2", "allergen_flag": null},
            {"item": "Toz hardal", "item_en": "Mustard powder", "amount": "1 kahve kaşığı", "amount_en": "1 tsp", "allergen_flag": "no_mustard_seed"},
            {"item": "Tuz", "item_en": "Salt", "amount": "Yeterince", "amount_en": "To taste", "allergen_flag": null},
            {"item": "Kaynar su", "item_en": "Boiling water", "amount": "1 çorba kaşığı", "amount_en": "1 tbsp", "allergen_flag": null},
            {"item": "Susam yağı veya asitsiz zeytinyağı", "item_en": "Sesame oil or low-acid olive oil", "amount": "500 gr / yarım lt", "amount_en": "500 g / 500 ml", "allergen_flag": "no_sesame"}
        ],
        "steps": [
            "Porselen bir kâseye yumurta sarıları, tuz ve toz hardal konur; tel çırpıcıyla bir iki defa karıştırılır.",
            "Kaynar su ilave edilir.",
            "Daima aynı yöne karıştırılarak damla damla yağ yedirilir (kıvam alana kadar sabırla devam edilir).",
            "2 limonun suyu sıkılıp karışıma eklenir.",
            "Sos kesilirse yeni bir yumurta sarısıyla baştan başlanır; kıvam tutunca diğeri ilave edilir."
        ],
        "steps_en": [
            "Place the egg yolks, salt, and mustard powder into a porcelain bowl and whisk once or twice.",
            "Add the boiling water.",
            "Continuously whisking in the same direction, drizzle in the oil drop by drop until emulsified and thickened.",
            "Squeeze in the juice of 2 lemons and mix well.",
            "If the mayonnaise splits, start again with a fresh egg yolk and gradually whisk the split mixture into it once it holds."
        ],
        "related_recipes": [
            {
                "id": "granny_mayonesli_balik_001",
                "title_key": "RECIPES.MAYONESLI_BALIK",
                "subtitle_tr": "Bu mayonezin kullanıldığı ana tarif",
                "subtitle_en": "Main dish using this homemade mayonnaise"
            }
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
