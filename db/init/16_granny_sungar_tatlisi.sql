-- ============================================================================
-- PROJECT: SmartRecipeAssistant
-- FILE: 16_granny_sungar_tatlisi.sql
-- DESCRIPTION: Adds Adeviye Çevik's handwritten "Süngar Tatlısı" recipe
--              to the 'granny' category with exact verbatim notebook text
--              and structured classic recipe steps/ingredients.
-- ============================================================================

INSERT INTO recipes (id, title_key, recipe_type, image_url, tag_keys, conflicting_allergens, base_recipe_json)
VALUES (
    'granny_sungar_tatlisi_001',
    'RECIPES.SUNGAR_TATLISI',
    'granny',
    '/images/recipes/sungar-tatlisi-adeviye.jpg',
    ARRAY['RECIPES.TAGS.GRANNY', 'RECIPES.TAGS.TRADITIONAL'],
    ARRAY['no_egg', 'no_gluten', 'no_wheat', 'no_almond', 'no_pistachio'],
    '{
        "servings": 8,
        "prep_time_min": 55,
        "image_position": "top",
        "images": [
            "/images/recipes/sungar-tatlisi-adeviye.jpg"
        ],
        "original_notebook_text": "-Süngar Tatlısı-\n\nMalzeme:\n8 yumurta 100gr irmik 500gr toz şeker 100 gr pirinç unu 1/4 limon\n\nyapılışı:\n8 yumurta akı yumurta tenceresinde çarpılarak kar haline getirilir. 4-5 ilâ yumurta sarısı ilâve edilip bir kaç defa sarı ile karıştırılır sonra elenmiş pirinç unu ve irmik ilâve edilip karıştırılır ucuna düz huni geçirilmiş torbaya geçirilir yağlanmış fırın tepsisine bir parmak ara ile ve yarım limon büyüklüğünde sıkılır orta hararetli fırında kırmızı renk alıncaya kadar pişirilir ve kenar bir kaba çıkarılır. Şeker bir lt su ile ateşe konur kaynayınca limon sıkılır 1-2 taşım daha kaynatılıp sıcakken hazırlanan hamurların üzerine dökülür kapağı örtülüp hafif ateşte şurubu koyulaşınca ateşden alınır soğuyunca servis tabağına alınır üzerine badem veya fıstık serpilir.",
        "ingredients": [
            {"item": "Yumurta (4–5 sarısı hamura, akları ayrı)", "item_en": "Eggs (whites separated, 4–5 yolks for batter)", "amount": "8 adet", "amount_en": "8", "allergen_flag": "no_egg"},
            {"item": "Toz şeker", "item_en": "Granulated sugar", "amount": "500 gr", "amount_en": "500 g", "allergen_flag": null},
            {"item": "İrmik", "item_en": "Semolina", "amount": "100 gr", "amount_en": "100 g", "allergen_flag": "no_gluten"},
            {"item": "Pirinç unu", "item_en": "Rice flour", "amount": "100 gr", "amount_en": "100 g", "allergen_flag": null},
            {"item": "Limon (şerbet için)", "item_en": "Lemon (for syrup)", "amount": "1/4 adet", "amount_en": "1/4", "allergen_flag": null},
            {"item": "Su (şerbet için)", "item_en": "Water (for syrup)", "amount": "1 lt", "amount_en": "1 liter", "allergen_flag": null},
            {"item": "Badem veya fıstık (süsleme için)", "item_en": "Almonds or pistachios (for garnish)", "amount": "Süsleme için", "amount_en": "For garnish", "allergen_flag": "no_almond"}
        ],
        "steps": [
            "8 yumurta akını ayrı bir kapta kar haline gelene kadar çırpın.",
            "4–5 yumurta sarısını ekleyip birkaç tur karıştırın; ardından elenmiş pirinç unu ve irmiği ilave edip harcı toparlayın.",
            "Ucuna düz huni takılmış yağlanmış sıkma torbasına alın; yağlanmış fırın tepsisine bir parmak aralıklı ve yarım limon büyüklüğünde sıkın.",
            "Orta ısılı fırında kızarana kadar pişirin ve ayrı bir kaba aktarın.",
            "Şeker ile 1 lt suyu ocağa koyup kaynatın; kaynayınca limon suyunu sıkıp 1–2 taşım daha kaynatın.",
            "Sıcak şerbeti tatlıların üzerine dökün, kapağını kapatıp hafif ateşte şurubu koyulaşana kadar çekmesini sağlayın.",
            "Ocaktan alıp soğuduktan sonra servis tabağına alın; üzerine badem veya fıstık serperek servis edin."
        ],
        "steps_en": [
            "Beat the 8 egg whites in a separate bowl until stiff peaks form.",
            "Add 4–5 egg yolks and fold a few times; then fold in the sifted rice flour and semolina until combined.",
            "Transfer the batter to a greased piping bag fitted with a plain nozzle, and pipe portions about the size of half a lemon spaced one finger-width apart onto a greased baking tray.",
            "Bake in a medium-heat oven until golden red, then transfer to a separate wide pot or dish.",
            "Bring the sugar and 1 liter of water to a boil; once boiling, squeeze in the lemon juice and boil for 1–2 more minutes.",
            "Pour the hot syrup over the baked pastries, cover with a lid, and simmer gently over low heat until the syrup thickens.",
            "Remove from heat, let cool completely, arrange on a serving platter, and sprinkle with almonds or pistachios."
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
