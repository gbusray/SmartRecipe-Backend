-- ============================================================================
-- PROJECT: SmartRecipeAssistant
-- FILE: 26_granny_sebzeli_mayonez.sql
-- DESCRIPTION: Adds Adeviye Çevik's handwritten "Sebzeli Mayonez (Rus Salatası)"
--              recipe to the 'granny' category with exact verbatim notebook text,
--              2 swipeable notebook pages, and links to Mayonez & Mayonesli Balık.
-- ============================================================================

INSERT INTO recipes (id, title_key, recipe_type, image_url, tag_keys, conflicting_allergens, base_recipe_json)
VALUES (
    'granny_sebzeli_mayonez_001',
    'RECIPES.SEBZELI_MAYONEZ',
    'granny',
    '/images/recipes/sebzeli-mayonez-adeviye-1.jpg',
    ARRAY['RECIPES.TAGS.GRANNY', 'RECIPES.TAGS.TRADITIONAL'],
    ARRAY['no_pea', 'no_egg', 'no_mustard_seed', 'no_sesame'],
    '{
        "servings": 6,
        "prep_time_min": 40,
        "image_position": "top",
        "images": [
            "/images/recipes/sebzeli-mayonez-adeviye-1.jpg",
            "/images/recipes/sebzeli-mayonez-adeviye-2.jpg"
        ],
        "original_notebook_text": "Sebseli Mayones ( Rus Salatası )\n\nMalzeme:\n250 gr patates\n250 gr havuç\n150 gr bezelye\n150 gr pancar\n50 gr gornişon\n\nYapılışı:\nHavuç bezelye patates pancar ayrı ayrı tuzlu su içinde haşlanır\ngörnison dahil olmamak üzere (garnütür için ayrıldıktan sonra) fındık büyüklüğünde küplere doğranır tuzlanır evvelce hazırlanmış mayonesin içine karıştırılır ekşisi azsa biraz limon sıkılır veya sirke dökülür salata olarak kullanılacaksa salata tabağına konup üzeri süslenir.",
        "ingredients": [
            {"item": "Patates", "item_en": "Potatoes", "amount": "250 gr", "amount_en": "250 g", "allergen_flag": null},
            {"item": "Havuç", "item_en": "Carrots", "amount": "250 gr", "amount_en": "250 g", "allergen_flag": null},
            {"item": "Bezelye", "item_en": "Peas", "amount": "150 gr", "amount_en": "150 g", "allergen_flag": "no_pea"},
            {"item": "Pancar", "item_en": "Beetroot", "amount": "150 gr", "amount_en": "150 g", "allergen_flag": null},
            {"item": "Kornişon turşu", "item_en": "Gherkins / Cornichons", "amount": "50 gr", "amount_en": "50 g", "allergen_flag": null},
            {"item": "Tuz", "item_en": "Salt", "amount": "Yeterince", "amount_en": "To taste", "allergen_flag": null},
            {"item": "Limon suyu veya sirke (isteğe göre)", "item_en": "Lemon juice or vinegar (to taste)", "amount": "Biraz", "amount_en": "A splash", "allergen_flag": null},
            {"item": "Hazırlanmış mayonez", "item_en": "Homemade mayonnaise", "amount": "1 ölçü", "amount_en": "1 batch", "allergen_flag": "no_egg"}
        ],
        "steps": [
            "Patates, havuç, bezelye ve pancarı ayrı ayrı tuzlu suda haşlayın.",
            "Garnitür için ayırdıklarınız dışında kalan sebzeleri (kornişon hariç) fındık büyüklüğünde küp doğrayın.",
            "Doğranan sebzeleri tuzlayıp önceden hazırladığınız mayonezle karıştırın; ekşiliği az gelirse biraz limon suyu veya sirke ekleyin.",
            "Tek başına salata olarak servis edecekseniz tabağa alıp üzerini süsleyin (balık tarifinin tabanında kullanacaksanız doğrudan balığın altına yayın)."
        ],
        "steps_en": [
            "Boil the potatoes, carrots, peas, and beetroot separately in salted water.",
            "After setting aside a portion for garnish, dice the remaining boiled vegetables (excluding the gherkins) into hazelnut-sized cubes.",
            "Season the diced vegetables with salt and fold them into the previously prepared mayonnaise; add a squeeze of lemon juice or a splash of vinegar if more acidity is needed.",
            "If serving on its own as a salad, transfer to a platter and garnish the top (if using as a base for fish in mayonnaise, spread directly beneath the fish)."
        ],
        "related_recipes": [
            {
                "id": "granny_mayones_001",
                "title_key": "RECIPES.MAYONES",
                "subtitle_tr": "Ev yapımı mayonez tarifi",
                "subtitle_en": "Homemade mayonnaise recipe"
            },
            {
                "id": "granny_mayonesli_balik_001",
                "title_key": "RECIPES.MAYONESLI_BALIK",
                "subtitle_tr": "Bu salatanın taban olarak kullanıldığı ana tarif",
                "subtitle_en": "Main fish dish served over this salad"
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
