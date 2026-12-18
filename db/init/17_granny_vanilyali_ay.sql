-- ============================================================================
-- PROJECT: SmartRecipeAssistant
-- FILE: 17_granny_vanilyali_ay.sql
-- DESCRIPTION: Adds Adeviye Çevik's handwritten "Vanilyalı Ay" recipe
--              to the 'granny' category with exact verbatim notebook text
--              and structured classic recipe steps/ingredients.
-- ============================================================================

INSERT INTO recipes (id, title_key, recipe_type, image_url, tag_keys, conflicting_allergens, base_recipe_json)
VALUES (
    'granny_vanilyali_ay_001',
    'RECIPES.VANILYALI_AY',
    'granny',
    '/images/recipes/vanilyali-ay-adeviye.jpg',
    ARRAY['RECIPES.TAGS.GRANNY', 'RECIPES.TAGS.TRADITIONAL'],
    ARRAY['no_gluten', 'no_wheat', 'no_dairy', 'no_almond'],
    '{
        "servings": 8,
        "prep_time_min": 45,
        "image_position": "top",
        "images": [
            "/images/recipes/vanilyali-ay-adeviye.jpg"
        ],
        "original_notebook_text": "Vanlyalı Ay\n\nMalzeme:\n275 gr un 200 gr tereyağ 100 gr badem vanilya 225 gr pudra şeker\n\nYapılışı:\nUn hamur tahtasına elenir ortası açılıp tereyağ konur bıçakla incecik kıyılır 100 gr badem haşlanarak kabuğu soyulur badem makinesinden geçirilir evvelce hazırlanan una ilâve edilir 75 gr pudra şeker ilâvesi ile yoğrulur 10-15 dakika dinnendikden sonra 2 fındık büyüklüğünde avuç içinde yuvarlanır sonra tahta üzerinde ince 5-6 cm lik uzunluğunda çubuklar yapılır ay şekli verilerek tepsiye koyup orta sıcaklık fırında beyaz renkte pişirilir sonra vanilyalı pudra şekere batırılıp servis tabağına alınır.",
        "ingredients": [
            {"item": "Un", "item_en": "Wheat flour", "amount": "275 gr", "amount_en": "275 g", "allergen_flag": "no_gluten"},
            {"item": "Tereyağı", "item_en": "Butter", "amount": "200 gr", "amount_en": "200 g", "allergen_flag": "no_dairy"},
            {"item": "Badem", "item_en": "Almonds", "amount": "100 gr", "amount_en": "100 g", "allergen_flag": "no_almond"},
            {"item": "Pudra şekeri (75 gr hamura, kalanı kaplama için)", "item_en": "Powdered sugar (75 g for dough, rest for coating)", "amount": "225 gr", "amount_en": "225 g", "allergen_flag": null},
            {"item": "Vanilya", "item_en": "Vanilla sugar", "amount": "1 paket / yeterince", "amount_en": "1 packet / to taste", "allergen_flag": null}
        ],
        "steps": [
            "Unu hamur tahtasına eleyin, ortasını açıp tereyağını koyun ve bıçakla incecik kıyın.",
            "100 gr bademi haşlayıp kabuklarını soyun, badem makinesinden (veya rondodan) geçirerek unlu karışıma ekleyin.",
            "75 gr pudra şekerini de ilave edip yoğurun; 10–15 dakika dinlendirin.",
            "Hamurdan 2 fındık büyüklüğünde parçalar alıp avuç içinde yuvarlayın, tahta üzerinde 5–6 cm\u0027lik ince çubuklar yapıp ay şekli verin.",
            "Tepsiye dizip orta ısılı fırında beyaz rengini koruyarak pişirin.",
            "Fırından çıkınca vanilyalı pudra şekerine bulayıp servis tabağına alın."
        ],
        "steps_en": [
            "Sift the flour onto a pastry board, make a well in the center, place the butter inside, and finely chop/cut it into the flour with a knife.",
            "Blanch the 100 g almonds, peel off their skins, grind them finely in an almond mill (or food processor), and add to the flour mixture.",
            "Add 75 g of the powdered sugar, knead into a smooth dough, and let rest for 10–15 minutes.",
            "Pinch off pieces about the size of 2 hazelnuts, roll in your palms, then shape on the board into thin 5–6 cm logs and curve into crescents.",
            "Arrange on a baking tray and bake in a medium oven while keeping them pale/white.",
            "While still warm from the oven, coat in vanilla-scented powdered sugar and transfer to a serving platter."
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
