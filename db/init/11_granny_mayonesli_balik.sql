-- ============================================================================
-- PROJECT: SmartRecipeAssistant
-- FILE: 11_granny_mayonesli_balik.sql
-- DESCRIPTION: Adds Adeviye Çevik's handwritten "Mayonesli Balık" recipe
--              to the 'granny' category with exact verbatim notebook text
--              and structured classic recipe steps/ingredients.
-- ============================================================================

INSERT INTO recipes (id, title_key, recipe_type, image_url, tag_keys, conflicting_allergens, base_recipe_json)
VALUES (
    'granny_mayonesli_balik_001',
    'RECIPES.MAYONESLI_BALIK',
    'granny',
    '/images/recipes/mayonesli-balik-adeviye.jpg',
    ARRAY['RECIPES.TAGS.GRANNY', 'RECIPES.TAGS.TRADITIONAL'],
    ARRAY['no_fish', 'no_egg', 'no_mustard_seed', 'no_celery', 'no_pepper'],
    '{
        "servings": 6,
        "prep_time_min": 65,
        "image_position": "top",
        "images": [
            "/images/recipes/mayonesli-balik-adeviye.jpg",
            "/images/recipes/mayonesli-balik-adeviye-2.jpg",
            "/images/recipes/mayonesli-balik-adeviye-3.jpg"
        ],
        "original_notebook_text": "Mayonesli Balık\n\nMalzeme:\n1,5 klgr balık\n150 gr soğan\n150 gr havuç\n150 gr kereviz\nbir tefne yaprağı\nbiraz tane karabiber\nyarım limon\ntuz\n\nYapılışı:\nBalığın pulları kazılır bağırsakları çıkarılır yıkanır 2 ila 3 parçaya bölünüp 2 lt kadar su ile bir tencereye konur ayıklanmış soğan havuç ve kereviz ilave edilir tefne yaprağı tuz karabiber ve yarım limon suyuda konduktan sonra kapağı örtülmeden kaynatılır kaynamasından itibaren orta ateşte 40-45 dakika pişirilir ateşden alınır zaman müsaitse suyunda soğutulur sonra çıkarılır kemik ve kılçıkları ayrılır servis tabağına konmuş rus salatası üzerine etler muntazam yerleştirilir 2 kaşığın tersi ile sıkıştırılarak balık şekli verilir üzerine bıçakla mayonez sürülür veya dişli hüniden sıkılarak mayonesle kapatılır kenarlarına incecik kıyılmış yeşil salata konur salatanın üzerine katı pişmiş ve doğranmış yumurta konur balığın üzeri sevke ve elde bulunan malzemeye göre ( pancar - havuç - bezelye - kornişon ve zeytinle) süslenir.\n\nMayones:\n2 yumurta sarısı\n2 limon\nbir kahve kaşığı toz hardal\ntuz\nbir çorba kaşığı kaynar su\n500 gr yarım lt susam veya asitsiz zeytinyağı.\n\nYapılışı:\nPorselen bir kâseye 2 yumurta sonra tuz hardal konur telle bir iki defa karıştırılır kaynar su ilâve edilir daima aynı tarafa karıştırılarak damla damla zeytinyağı içirilir 2 limon sıkılır bozulursa bir yumurta ile tekrar edilip tutunca diğeri ilâve edilir.\n\nSebseli Mayones ( Rus Salatası )\n\nMalzeme:\n250 gr patates\n250 gr havuç\n150 gr bezelye\n150 gr pancar\n50 gr gornişon\n\nYapılışı:\nHavuç bezelye patates pancar ayrı ayrı tuzlu su içinde haşlanır\ngörnison dahil olmamak üzere (garnütür için ayrıldıktan sonra) fındık büyüklüğünde küplere doğranır tuzlanır evvelce hazırlanmış mayonesin içine karıştırılır ekşisi azsa biraz limon sıkılır veya sirke dökülür salata olarak kullanılacaksa salata tabağına konup üzeri süslenir.",
        "ingredients": [
            {"item": "Balık", "item_en": "Whole Fish", "amount": "1,5 kg", "amount_en": "1.5 kg", "allergen_flag": "no_fish"},
            {"item": "Soğan", "item_en": "Onion", "amount": "150 gr", "amount_en": "150 g", "allergen_flag": null},
            {"item": "Havuç", "item_en": "Carrot", "amount": "150 gr", "amount_en": "150 g", "allergen_flag": null},
            {"item": "Kereviz", "item_en": "Celery", "amount": "150 gr", "amount_en": "150 g", "allergen_flag": "no_celery"},
            {"item": "Defne yaprağı", "item_en": "Bay leaf", "amount": "1 adet", "amount_en": "1 leaf", "allergen_flag": null},
            {"item": "Tane karabiber", "item_en": "Whole black peppercorns", "amount": "Biraz", "amount_en": "A pinch", "allergen_flag": "no_pepper"},
            {"item": "Limon", "item_en": "Lemon", "amount": "Yarım", "amount_en": "Half", "allergen_flag": null},
            {"item": "Tuz", "item_en": "Salt", "amount": "Yeterince", "amount_en": "To taste", "allergen_flag": null}
        ],
        "steps": [
            "Balığın pulları kazınır, bağırsakları çıkarılır, yıkanır ve 2 ila 3 parçaya bölünüp 2 lt kadar su ile bir tencereye konur.",
            "Ayıklanmış soğan, havuç ve kereviz ilave edilir; defne yaprağı, tuz, karabiber ve yarım limon suyu da konulduktan sonra kapağı örtülmeden kaynatılır.",
            "Kaynamasından itibaren orta ateşte 40-45 dakika pişirilir.",
            "Ateşten alınır, zaman müsaitse suyunda soğutulur, sonra çıkarılır.",
            "Kemik ve kılçıkları ayrılır; servis tabağına konmuş Rus salatası üzerine etler muntazam yerleştirilir, 2 kaşığın tersi ile sıkıştırılarak balık şekli verilir.",
            "Üzerine bıçakla mayonez sürülür veya dişli huniden sıkılarak mayonezle kapatılır.",
            "Kenarlarına incecik kıyılmış yeşil salata konur; salatanın üzerine katı pişmiş ve doğranmış yumurta konur, balığın üzeri zevke ve elde bulunan malzemeye göre (pancar, havuç, bezelye, kornişon ve zeytinle) süslenir."
        ],
        "steps_en": [
            "Scale and gut the fish, wash thoroughly, cut into 2 to 3 pieces, and place in a pot with about 2 liters of water.",
            "Add peeled onion, carrot, and celery along with the bay leaf, salt, peppercorns, and half a lemon juice; bring to a boil uncovered.",
            "Once boiling, simmer over medium heat for 40–45 minutes.",
            "Remove from heat; if time allows, let the fish cool in its cooking broth before taking it out.",
            "Remove bones cleanly, arrange the fish fillets neatly over Russian salad on a serving platter, and press gently with the backs of two spoons to restore a fish shape.",
            "Spread mayonnaise over the top with a knife or pipe it through a fluted nozzle to coat evenly.",
            "Garnish the sides with finely shredded green lettuce and chopped hard-boiled egg, then decorate the top to taste with beet, carrot, peas, gherkins, and olives."
        ],
        "related_recipes": [
            {
                "id": "granny_mayones_001",
                "title_key": "RECIPES.MAYONES",
                "subtitle_tr": "Tarifte kullanılan ev yapımı mayonez tarifi",
                "subtitle_en": "Homemade mayonnaise recipe used in this dish"
            },
            {
                "id": "granny_sebzeli_mayonez_001",
                "title_key": "RECIPES.SEBZELI_MAYONEZ",
                "subtitle_tr": "Balığın altına serilen Rus salatası tarifi",
                "subtitle_en": "Russian salad base served beneath the fish"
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
