-- ============================================================================
-- PROJECT: SmartRecipeAssistant
-- FILE: 10_home_legends_recipes_catalog.sql
-- DESCRIPTION: Idempotent bilingual (TR + EN) Home Legends catalog entries —
--              signature recipes from admin's family and home kitchens.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. KUNTA-KİNTE (ISLAK KEK) / KUNTA-KINTE (TURKISH WET CHOCOLATE CAKE)
-- ----------------------------------------------------------------------------
INSERT INTO recipes (id, title_key, recipe_type, image_url, tag_keys, conflicting_allergens, base_recipe_json)
VALUES (
    'home_legend_kunta_kinte_001',
    'RECIPES.HOME_KUNTA_KINTE',
    'home_legends',
    'https://i.ytimg.com/vi/LYzaUV-o8vc/hqdefault.jpg',
    ARRAY['RECIPES.TAGS.HOME_LEGENDS', 'RECIPES.TAGS.DESSERT', 'RECIPES.TAGS.CONTAINS_GLUTEN', 'RECIPES.TAGS.CONTAINS_DAIRY', 'RECIPES.TAGS.CONTAINS_EGG'],
    ARRAY['gluten_free', 'dairy_free', 'no_egg'],
    '{
        "servings": 12,
        "prep_time_min": 45,
        "source_url": null,
        "source_label": "Home Legends — Aile Mutfağı",
        "source_note_tr": "Adminin aile ve ev mutfağından gelen, sosu pişirmeden önce harçtan ayrılıp soğuk kekin üzerine dökülen klasik ve unutulmaz ev yapımı Kunta-Kinte (ıslak kek) tarifidir.",
        "source_note_en": "A signature recipe from admin''s family and home kitchens—a beloved homemade Kunta-Kinte (wet chocolate cake) where one glass of cocoa sauce is reserved before adding oil and flour, then poured over the cooled sliced cake.",
        "ingredients": [
            {"item": "Yumurta", "amount": "2 adet", "allergen_flag": "no_egg"},
            {"item": "Toz Şeker", "amount": "1,5 su bardağı (300 ml / ~270 g)", "allergen_flag": null},
            {"item": "Süt", "amount": "1 su bardağı (200 ml)", "allergen_flag": "dairy_free"},
            {"item": "Kakao", "amount": "3 yemek kaşığı (~25-30 g)", "allergen_flag": null, "note": "Yoğun çikolata tadı için damak tadına göre ayarlanabilir"},
            {"item": "Sıvı Yağ", "amount": "1 su bardağı (200 ml)", "allergen_flag": null, "note": "1 su bardağı sos ayrıldıktan sonra eklenir"},
            {"item": "Buğday Unu", "amount": "1,5 su bardağı (300 ml / ~180 g)", "allergen_flag": "gluten_free", "note": "1 su bardağı sos ayrıldıktan sonra elenerek eklenir"},
            {"item": "Kabartma Tozu", "amount": "1 paket (10 g)", "allergen_flag": null, "note": "1 su bardağı sos ayrıldıktan sonra unla birlikte eklenir"}
        ],
        "steps": [
            "Geniş bir karıştırma kabına 2 adet yumurta, 1,5 su bardağı (300 ml) toz şeker, 1 su bardağı (200 ml) süt ve kakaoyu alıp şeker eriyip pürüzsüz bir karışım olana kadar iyice çırpın.",
            "Önemli Aşama: Un, kabartma tozu ve sıvı yağı eklemeden önce bu kakaolu karışımdan 1 su bardağı (200 ml) sos olarak ayırın ve kullanana kadar buzdolabında bekletin.",
            "Kalan kek karışımına 1 su bardağı (200 ml) sıvı yağı ekleyip karıştırın; ardından 1,5 su bardağı (300 ml) elenmiş un ve 1 paket kabartma tozunu ilave edip topaksız, akışkan bir kek harcı elde edene kadar çırpın.",
            "Harcı hafifçe yağlanmış (veya yağlı kağıt serilmiş) orta boy fırın kabına dökün ve önceden ısıtılmış 175-180°C fırında kürdan temiz çıkana kadar yaklaşık 30-35 dakika pişirin.",
            "Fırından çıkardığınız keki tamamen soğumaya bırakın. Soğuduktan sonra dilimleyin ve sosu her yerine çekmesi için dilimlerin üzerine kürdanla bolca delikler açın.",
            "Buzdolabında beklettiğiniz 1 su bardağı (200 ml) soğuk kakaolu sosu dilimlenmiş ve delinmiş kekin üzerine eşit şekilde dökün. Sosu tamamen çekip dinlendikten sonra servis edin."
        ],
        "safety_notes": [
            "Orijinal aile tekniğinde sos, un ve yağ eklenmeden önce yumurtalı karışımdan ayrılır; çiğ yumurta tüketmek istemeyenler ayırdıkları sosu küçük bir sos tenceresinde kısık ateşte sürekli karıştırarak ısıtıp soğutabilir veya pastörize yumurta tercih edebilir.",
            "Glütensiz veya süt ürünsüz versiyon için sağdaki Yapay Zeka ile Uyarla butonunu kullanabilirsiniz."
        ],
        "en": {
            "ingredients": [
                {"item": "Eggs", "amount": "2 large", "allergen_flag": "no_egg"},
                {"item": "Granulated Sugar", "amount": "1.5 cups (300 ml / ~270 g)", "allergen_flag": null},
                {"item": "Milk", "amount": "1 cup (200 ml)", "allergen_flag": "dairy_free"},
                {"item": "Unsweetened Cocoa Powder", "amount": "3 tbsp (~25-30 g)", "allergen_flag": null, "note": "Adjust to taste for a richer cocoa flavor"},
                {"item": "Vegetable Oil", "amount": "1 cup (200 ml)", "allergen_flag": null, "note": "Added only after reserving 1 cup of sauce"},
                {"item": "All-Purpose Wheat Flour", "amount": "1.5 cups (300 ml / ~180 g)", "allergen_flag": "gluten_free", "note": "Sifted and added after reserving 1 cup of sauce"},
                {"item": "Baking Powder", "amount": "1 packet (10 g)", "allergen_flag": null, "note": "Added with flour after reserving 1 cup of sauce"}
            ],
            "steps": [
                "In a large mixing bowl, whisk 2 eggs, 1.5 cups (300 ml) sugar, 1 cup (200 ml) milk, and cocoa powder until smooth and the sugar dissolves.",
                "Key Step: Before adding oil, flour, or baking powder, scoop out 1 cup (200 ml) of this cocoa mixture to use as the topping sauce and chill it in the refrigerator.",
                "Stir 1 cup (200 ml) vegetable oil into the remaining batter, then sift in 1.5 cups (300 ml) flour and 1 packet baking powder; mix until smooth and lump-free.",
                "Pour into a lightly greased or parchment-lined medium baking pan and bake in a preheated 175-180°C oven for 30-35 minutes until a toothpick inserted in the center comes out clean.",
                "Allow the baked cake to cool completely. Once cool, slice it into squares and poke holes all over each piece with a toothpick.",
                "Pour the chilled 1 cup (200 ml) cocoa sauce evenly over the sliced, poked cake. Let rest until fully absorbed, then serve."
            ],
            "safety_notes": [
                "In the traditional home method, the sauce is reserved from the initial egg-milk-sugar-cocoa base before oil and flour; if you prefer to avoid raw egg in the topping, gently heat the reserved sauce over low heat while whisking until thickened, then cool before pouring (or use pasteurized eggs).",
                "Click Adapt with AI to generate a gluten-free, dairy-free, or egg-free Kunta-Kinte version."
            ]
        }
    }'::jsonb
)
ON CONFLICT (id) DO UPDATE SET
    title_key = EXCLUDED.title_key,
    recipe_type = EXCLUDED.recipe_type,
    image_url = EXCLUDED.image_url,
    tag_keys = EXCLUDED.tag_keys,
    conflicting_allergens = EXCLUDED.conflicting_allergens,
    base_recipe_json = EXCLUDED.base_recipe_json;

-- ----------------------------------------------------------------------------
-- 2. HAŞHAŞLI REVANİ / POPPY SEED SEMOLINA CAKE (HAŞHAŞLI REVANİ)
-- ----------------------------------------------------------------------------
INSERT INTO recipes (id, title_key, recipe_type, image_url, tag_keys, conflicting_allergens, base_recipe_json)
VALUES (
    'home_legend_hashasli_revani_002',
    'RECIPES.HOME_HASHASLI_REVANI',
    'home_legends',
    'https://i.ytimg.com/vi/ikl74DzXwh4/sddefault.jpg',
    ARRAY['RECIPES.TAGS.HOME_LEGENDS', 'RECIPES.TAGS.DESSERT', 'RECIPES.TAGS.CONTAINS_GLUTEN', 'RECIPES.TAGS.CONTAINS_DAIRY', 'RECIPES.TAGS.CONTAINS_EGG'],
    ARRAY['gluten_free', 'dairy_free', 'no_egg', 'no_poppy_seed', 'no_citrus'],
    '{
        "servings": 12,
        "prep_time_min": 55,
        "source_url": null,
        "source_label": "Home Legends — Aile Mutfağı",
        "source_note_tr": "Adminin aile ve ev mutfağından gelen, limon kabuğu aromalı, sıcak keke sıcak şerbet dökülerek hazırlanan ve ipeksi sütlü kremayla taçlandırılan özel Haşhaşlı Revani tarifidir.",
        "source_note_en": "A signature recipe from admin''s family and home kitchens—a fragrant lemon-zest poppy seed semolina cake (Haşhaşlı Revani) soaked hot-on-hot with warm syrup and topped with a light, silky milk cream.",
        "ingredients": [
            {"item": "Yumurta", "amount": "4 adet", "allergen_flag": "no_egg", "note": "Keki için"},
            {"item": "Toz Şeker", "amount": "1 su bardağı (200 ml / ~180 g)", "allergen_flag": null, "note": "Keki için"},
            {"item": "Süt", "amount": "1 su bardağı (200 ml)", "allergen_flag": "dairy_free", "note": "Keki için"},
            {"item": "İrmik", "amount": "1 su bardağı (200 ml / ~165 g)", "allergen_flag": "gluten_free", "note": "Keki için"},
            {"item": "Mavi Haşhaş", "amount": "1 su bardağı (200 ml)", "allergen_flag": "no_poppy_seed", "note": "Keki için"},
            {"item": "Sıvı Yağ", "amount": "1/2 su bardağı (100 ml)", "allergen_flag": null, "note": "Keki için"},
            {"item": "Buğday Unu", "amount": "1,5 su bardağı (300 ml / ~180 g)", "allergen_flag": "gluten_free", "note": "Keki için"},
            {"item": "Kabartma Tozu", "amount": "2 paket (20 g)", "allergen_flag": null, "note": "Keki için"},
            {"item": "Limon Kabuğu Rendesi", "amount": "1 adet limon", "allergen_flag": "no_citrus", "note": "Keki için — ferah aroma verir"},
            {"item": "Toz Şeker", "amount": "4 su bardağı (4 x 200 ml)", "allergen_flag": null, "note": "Şerbeti için"},
            {"item": "Sıcak Su", "amount": "4 su bardağı (800 ml)", "allergen_flag": null, "note": "Şerbeti için — kek de şerbet de sıcak olacak"},
            {"item": "Süt", "amount": "4 su bardağı (800 ml)", "allergen_flag": "dairy_free", "note": "Kreması için"},
            {"item": "Toz Şeker", "amount": "4 su bardağı (4 x 200 ml)", "allergen_flag": null, "note": "Kreması için"},
            {"item": "Buğday Unu", "amount": "1 yemek kaşığı (tepeleme)", "allergen_flag": "gluten_free", "note": "Kreması için"},
            {"item": "Nişasta", "amount": "1 yemek kaşığı (15 ml)", "allergen_flag": null, "note": "Kreması için"}
        ],
        "steps": [
            "Keki için geniş bir kapta 4 adet yumurta ve 1 su bardağı (200 ml) toz şekeri rengi açılıp köpürene kadar iyice çırpın.",
            "1 su bardağı (200 ml) süt, 1/2 su bardağı (100 ml) sıvı yağ ve 1 adet limon kabuğu rendesini ekleyip karıştırın.",
            "1 su bardağı (200 ml) irmik, 1 su bardağı (200 ml) haşhaş, 1,5 su bardağı (300 ml) elenmiş un ve 2 paket kabartma tozunu ekleyip homojen olana kadar çırpın.",
            "Harcı yağlanmış geniş dikdörtgen fırın tepsisine (borcam) dökün ve önceden ısıtılmış 175-180°C fırında üzeri kızarıp kürdan temiz çıkana kadar yaklaşık 30-35 dakika pişirin.",
            "Kek pişmeye yakınken şerbeti hazırlayın: 4 su bardağı toz şeker ve 4 su bardağı (800 ml) sıcak suyu tencereye alıp şeker tamamen eriyip hafifçe kaynayana kadar (5-10 dk) pişirin.",
            "Önemli Aşama (İkisi de Sıcak): Fırından yeni çıkan sıcak kekin üzerine sıcak şerbeti her yerine eşit şekilde gezdirip şerbetini çekmesi ve soğuması için dinlendirin.",
            "Kreması için tencereye 4 su bardağı (800 ml) süt, 4 su bardağı (4 x 200 ml) toz şeker, 1 tepeleme yemek kaşığı un ve 1 yemek kaşığı nişastayı alıp çırpma teliyle pürüzsüzleştirin; orta ateşte sürekli karıştırarak kıvam alıp kaynayana kadar pişirin.",
            "Ilıyan pürüzsüz kremayı şerbetini çekmiş revaninin üzerine düzgünce yayın. Buzdolabında en az 2-3 saat dinlendirdikten sonra dilimleyerek servis edin."
        ],
        "safety_notes": [
            "Tarif glüten (buğday unu ve irmik), süt ürünü, yumurta, haşhaş tohumu ve turunçgil (limon kabuğu) içerir.",
            "Şerbetli keklerin dokusunu korumak için sıcak şerbeti fırından çıkan sıcak kekin üzerine yavaşça kepçe ile gezdirmek en iyi sonucu verir."
        ],
        "en": {
            "ingredients": [
                {"item": "Eggs", "amount": "4 large", "allergen_flag": "no_egg", "note": "For the cake"},
                {"item": "Granulated Sugar", "amount": "1 cup (200 ml / ~180 g)", "allergen_flag": null, "note": "For the cake"},
                {"item": "Milk", "amount": "1 cup (200 ml)", "allergen_flag": "dairy_free", "note": "For the cake"},
                {"item": "Semolina", "amount": "1 cup (200 ml / ~165 g)", "allergen_flag": "gluten_free", "note": "For the cake"},
                {"item": "Blue Poppy Seeds", "amount": "1 cup (200 ml)", "allergen_flag": "no_poppy_seed", "note": "For the cake"},
                {"item": "Vegetable Oil", "amount": "1/2 cup (100 ml)", "allergen_flag": null, "note": "For the cake"},
                {"item": "All-Purpose Wheat Flour", "amount": "1.5 cups (300 ml / ~180 g)", "allergen_flag": "gluten_free", "note": "For the cake"},
                {"item": "Baking Powder", "amount": "2 packets (20 g)", "allergen_flag": null, "note": "For the cake"},
                {"item": "Lemon Zest", "amount": "Zest of 1 lemon", "allergen_flag": "no_citrus", "note": "For the cake — bright citrus aroma"},
                {"item": "Granulated Sugar", "amount": "4 cups (4 x 200 ml)", "allergen_flag": null, "note": "For the syrup"},
                {"item": "Hot Water", "amount": "4 cups (800 ml)", "allergen_flag": null, "note": "For the syrup — poured hot over hot cake"},
                {"item": "Milk", "amount": "4 cups (800 ml)", "allergen_flag": "dairy_free", "note": "For the cream topping"},
                {"item": "Granulated Sugar", "amount": "4 cups (4 x 200 ml)", "allergen_flag": null, "note": "For the cream topping"},
                {"item": "Wheat Flour", "amount": "1 heaped tbsp", "allergen_flag": "gluten_free", "note": "For the cream topping"},
                {"item": "Cornstarch / Starch", "amount": "1 tbsp (15 ml)", "allergen_flag": null, "note": "For the cream topping"}
            ],
            "steps": [
                "Beat 4 eggs and 1 cup (200 ml) sugar in a large mixing bowl until pale and frothy.",
                "Add 1 cup (200 ml) milk, 1/2 cup (100 ml) vegetable oil, and the zest of 1 lemon; whisk to combine.",
                "Fold in 1 cup (200 ml) semolina, 1 cup (200 ml) poppy seeds, 1.5 cups (300 ml) sifted flour, and 2 packets baking powder until smooth.",
                "Pour into a lightly greased large rectangular baking dish and bake in a preheated 175-180°C oven for 30-35 minutes until golden and a toothpick comes out clean.",
                "Shortly before the cake finishes baking, prepare the syrup: simmer 4 cups sugar and 4 cups (800 ml) hot water for 5-10 minutes until fully dissolved and lightly bubbling.",
                "Key Step (Hot-on-Hot): Pour the hot syrup evenly over the piping-hot cake straight out of the oven, then let it absorb and cool.",
                "For the cream topping, whisk 4 cups (800 ml) milk, 4 cups (4 x 200 ml) sugar, 1 heaped tbsp flour, and 1 tbsp starch in a saucepan; cook over medium heat while stirring continuously until thickened and bubbling.",
                "Spread the slightly cooled silky cream evenly over the soaked revani. Chill in the refrigerator for at least 2-3 hours before slicing and serving."
            ],
            "safety_notes": [
                "Contains gluten (wheat flour and semolina), dairy, egg, poppy seeds, and citrus (lemon zest).",
                "Ladle the hot syrup slowly and evenly over the hot cake right out of the oven for the best moist texture."
            ]
        }
    }'::jsonb
)
ON CONFLICT (id) DO UPDATE SET
    title_key = EXCLUDED.title_key,
    recipe_type = EXCLUDED.recipe_type,
    image_url = EXCLUDED.image_url,
    tag_keys = EXCLUDED.tag_keys,
    conflicting_allergens = EXCLUDED.conflicting_allergens,
    base_recipe_json = EXCLUDED.base_recipe_json;
