-- ============================================================================
-- PROJECT: SmartRecipeAssistant
-- FILE: 07_classic_recipes_catalog.sql
-- DESCRIPTION: Idempotent bilingual (TR + EN) Classic Recipes catalog entries
--              with structured ingredients, steps, allergen flags, related
--              recipe links, appliance tips, and source attribution.
-- ============================================================================

-- Remove superseded mock legacy entries (replaced by real curated classic recipes)
DELETE FROM recipes WHERE id IN ('legacy_sw_meatballs_001', 'legacy_trilece_003');

-- ----------------------------------------------------------------------------
-- 1. EV YAPIMI HAMBURGER KÖFTESİ / HOMEMADE BEEF BURGER PATTY
-- ----------------------------------------------------------------------------
INSERT INTO recipes (id, title_key, recipe_type, image_url, tag_keys, conflicting_allergens, base_recipe_json)
VALUES (
    'classic_burger_002',
    'RECIPES.BURGER',
    'classic',
    'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&fit=crop&q=80&w=800',
    ARRAY['RECIPES.TAGS.CLASSIC', 'RECIPES.TAGS.MAIN_DISH', 'RECIPES.TAGS.HIGH_PROTEIN', 'ALLERGENS.GLUTEN_FREE', 'ALLERGENS.DAIRY_FREE'],
    ARRAY['no_red_meat', 'no_tomato', 'no_pepper'],
    '{
        "servings": 2,
        "prep_time_min": 25,
        "related_recipes": [
            {
                "id": "classic_burger_bun_009",
                "title_key": "RECIPES.CLASSIC_BURGER_BUN",
                "subtitle_tr": "Bu sulu hamburger köftesi için yumuşacık ev yapımı susamlı hamburger ekmeği",
                "subtitle_en": "Soft homemade sesame burger buns to pair with this juicy patty"
            }
        ],
        "ingredients": [
            {"item": "Dana Döş Kıyma", "amount": "500 g", "allergen_flag": "no_red_meat", "note": "Köfte başı yaklaşık 200 g dana döş kullanılır; ideal yağ oranı sulu doku verir"},
            {"item": "Ketçap", "amount": "1 yemek kaşığı (15 ml)", "allergen_flag": "no_tomato", "note": "Hafif tatlılık ve karamelizasyon için"},
            {"item": "Tuz", "amount": "1 çay kaşığı (5 g)", "allergen_flag": null},
            {"item": "Taze Çekilmiş Karabiber", "amount": "1/2 çay kaşığı", "allergen_flag": "no_pepper"}
        ],
        "steps": [
            "500 g dana döş kıymayı geniş bir kaba alın; 1 yemek kaşığı (15 ml) ketçap, tuz ve karabiberi ekleyip eti sıkmadan, sadece malzemeler bütünleşene kadar nazikçe harmanlayın.",
            "Harçtan köfte başı yaklaşık 200 g olacak şekilde (500 g kıymadan 2 büyük veya 3 orta boy) kalın hamburger köfteleri şekillendirin. Pişerken ortasının şişmemesi için merkezine parmağınızla hafif bir çukur açın.",
            "Kalın tabanlı veya döküm tavayı iyice ısıtın; köftelerin her iki yüzünü yüksek ateşte güzelce karamelize olup mühürlenene kadar 2-3’er dakika pişirin.",
            "Pişirme Püf Noktası: Köfteler kalın olduğu için yalnızca tavada mühürlemek içini tam pişirmeyebilir; dışını mühürledikten sonra fırına uygun tavayla (veya fırın tepsisine alarak) 180-190°C fırına sürün ve istediğiniz pişme derecesine göre 6-10 dakika daha pişirin.",
            "Fırından çıkardığınız köfteleri kesmeden/ekmeğe koymadan önce 2-3 dakika dinlendirin ki suyunu içinde tutsun; ardından ev yapımı hamburger ekmeğiyle servis edin."
        ],
        "safety_notes": [
            "Köfte harcı doğal olarak glütensiz, süt ürünsüz ve yumurtasızdır.",
            "Domates kısıtlamanız varsa 1 yemek kaşığı ketçabı çıkarabilir veya AI ile uyarlayabilirsiniz."
        ],
        "en": {
            "ingredients": [
                {"item": "Ground Beef Brisket", "amount": "500 g", "allergen_flag": "no_red_meat", "note": "Use approx. 200 g beef brisket per patty; its fat ratio keeps the burger juicy"},
                {"item": "Ketchup", "amount": "1 tbsp (15 ml)", "allergen_flag": "no_tomato", "note": "Adds subtle sweetness and caramelization"},
                {"item": "Salt", "amount": "1 tsp (5 g)", "allergen_flag": null},
                {"item": "Freshly Ground Black Pepper", "amount": "1/2 tsp", "allergen_flag": "no_pepper"}
            ],
            "steps": [
                "Place 500 g ground beef brisket in a bowl; gently combine with 1 tbsp (15 ml) ketchup, salt, and black pepper without overworking the meat.",
                "Shape thick patties of roughly 200 g each (2 large or 3 medium patties from 500 g). Press a shallow thumb dimple in the center so they stay flat while cooking.",
                "Heat a heavy-bottomed or cast-iron skillet until very hot; sear the patties for 2-3 minutes per side over high heat until nicely browned and caramelized.",
                "Cooking Tip: Because thick patties may remain undercooked inside after searing alone, transfer the skillet (or place patties on a baking sheet) into a 180-190°C oven for 6-10 minutes until cooked to your desired doneness.",
                "Rest the patties for 2-3 minutes after removing from the oven so the juices redistribute, then serve inside homemade burger buns."
            ],
            "safety_notes": [
                "This patty mix is naturally gluten-free, dairy-free, and egg-free.",
                "If you have a tomato restriction, omit the 1 tbsp ketchup or adapt with AI."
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
-- 2. EV YAPIMI HAMBURGER EKMEĞİ / HOMEMADE SESAME BURGER BUNS
-- ----------------------------------------------------------------------------
INSERT INTO recipes (id, title_key, recipe_type, image_url, tag_keys, conflicting_allergens, base_recipe_json)
VALUES (
    'classic_burger_bun_009',
    'RECIPES.CLASSIC_BURGER_BUN',
    'classic',
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRMJZ2EmGifBw_zTVV8-LzxAvRCqflK-_BlVvLsuAA7buMvJmEO6wdxh9su&s=10',
    ARRAY['RECIPES.TAGS.CLASSIC', 'RECIPES.TAGS.BREAD', 'RECIPES.TAGS.CONTAINS_GLUTEN', 'RECIPES.TAGS.CONTAINS_DAIRY', 'RECIPES.TAGS.CONTAINS_EGG', 'RECIPES.TAGS.CONTAINS_SESAME'],
    ARRAY['gluten_free', 'dairy_free', 'no_egg', 'no_sesame'],
    '{
        "servings": 8,
        "prep_time_min": 90,
        "related_recipes": [
            {
                "id": "classic_burger_002",
                "title_key": "RECIPES.BURGER",
                "subtitle_tr": "Bu yumuşacık ekmeklerin içine 200 g dana döşten ev yapımı hamburger köftesi",
                "subtitle_en": "Juicy 200 g beef brisket homemade burger patties to serve inside these buns"
            }
        ],
        "ingredients": [
            {"item": "Ilık Su", "amount": "1,5 su bardağı (300 ml)", "allergen_flag": null, "note": "Hamuru için"},
            {"item": "Ilık Süt", "amount": "0,5 su bardağı (100 ml)", "allergen_flag": "dairy_free", "note": "Hamuru için"},
            {"item": "Maya (İnstant / Kuru)", "amount": "1 paket (10 g)", "allergen_flag": null, "note": "Hamuru için"},
            {"item": "Toz Şeker", "amount": "2 yemek kaşığı (30 g)", "allergen_flag": null, "note": "Hamuru için"},
            {"item": "Tuz", "amount": "1 çay kaşığı (5 g)", "allergen_flag": null, "note": "Hamuru için"},
            {"item": "Yumurta", "amount": "1 adet", "allergen_flag": "no_egg", "note": "Hamuru için"},
            {"item": "Buğday Unu", "amount": "Yaklaşık 5 su bardağı (5 x 200 ml / ~600 g)", "allergen_flag": "gluten_free", "note": "Kontrollü ekleyin; yumuşak ve hafif ele yapışan bir hamur olmalı"},
            {"item": "Tereyağı", "amount": "2 yemek kaşığı (~30 g)", "allergen_flag": "dairy_free", "note": "Oda sıcaklığında yumuşamış — hamuru toparlarken eklenir"},
            {"item": "Yumurta", "amount": "1 adet", "allergen_flag": "no_egg", "note": "Üzeri için (çırpılmış)"},
            {"item": "Susam", "amount": "Biraz (~1-2 yemek kaşığı)", "allergen_flag": "no_sesame", "note": "Üzeri için"}
        ],
        "steps": [
            "Yoğurma kabına 1,5 su bardağı (300 ml) ılık su, 0,5 su bardağı (100 ml) ılık süt, 1 paket maya ve 2 yemek kaşığı şekeri alıp karıştırın; mayanın aktifleşmesi için 5 dakika bekleyin.",
            "1 adet yumurta ve 1 çay kaşığı tuzu ekleyip karıştırın. Ardından yaklaşık 5 su bardağı (5 x 200 ml) unu kontrollü şekilde azar azar ekleyerek yumuşak bir hamur yoğurun.",
            "Hamur toparlanınca oda sıcaklığındaki 2 yemek kaşığı tereyağını hamura yedirin; pürüzsüz, elastik ve yumuşak bir kıvam alana kadar 5-6 dakika daha yoğurun.",
            "Hamurun üzerini streç film veya temiz bir bezle örtüp ılık ortamda hacmi iki katına çıkana kadar (yaklaşık 45-60 dakika) mayalanmaya bırakın.",
            "Mayalanan hamurun gazını nazikçe alıp 8-10 eşit bezeye bölün, yuvarlayarak yağlı kağıt serili fırın tepsisine aralıklı yerleştirin ve 20-25 dakika tepsi mayası verin.",
            "Üzerlerine çırpılmış 1 adet yumurtayı hamuru söndürmeden fırçayla sürün ve susam serpin.",
            "Önceden ısıtılmış 200°C fansız alt-üst ayar fırında üzerleri altın rengini alana kadar yaklaşık 15-20 dakika pişirin. Fırından çıkınca üzerine temiz bir bez örterek 5-10 dakika dinlendirin."
        ],
        "safety_notes": [
            "En iyi kabarma ve yumuşaklık için fırının 200°C fansız alt-üst ayarında pişirilmesi önerilir.",
            "Süt ürünü veya susam hassasiyetiniz varsa Yapay Zeka ile Uyarla butonundan süt yerine sade maden suyu/su ve susamsız versiyon alabilirsiniz."
        ],
        "en": {
            "ingredients": [
                {"item": "Warm Water", "amount": "1.5 cups (300 ml)", "allergen_flag": null, "note": "For the dough"},
                {"item": "Warm Milk", "amount": "0.5 cup (100 ml)", "allergen_flag": "dairy_free", "note": "For the dough"},
                {"item": "Instant / Active Dry Yeast", "amount": "1 packet (10 g)", "allergen_flag": null, "note": "For the dough"},
                {"item": "Granulated Sugar", "amount": "2 tbsp (30 g)", "allergen_flag": null, "note": "For the dough"},
                {"item": "Salt", "amount": "1 tsp (5 g)", "allergen_flag": null, "note": "For the dough"},
                {"item": "Egg", "amount": "1 large", "allergen_flag": "no_egg", "note": "For the dough"},
                {"item": "All-Purpose Wheat Flour", "amount": "Approx. 5 cups (5 x 200 ml / ~600 g)", "allergen_flag": "gluten_free", "note": "Add gradually until a soft, slightly tacky dough forms"},
                {"item": "Butter", "amount": "2 tbsp (~30 g)", "allergen_flag": "dairy_free", "note": "Softened at room temperature — kneaded in once dough comes together"},
                {"item": "Egg", "amount": "1 large", "allergen_flag": "no_egg", "note": "For egg wash topping (beaten)"},
                {"item": "Sesame Seeds", "amount": "1-2 tbsp", "allergen_flag": "no_sesame", "note": "For topping"}
            ],
            "steps": [
                "Combine 1.5 cups (300 ml) warm water, 0.5 cup (100 ml) warm milk, 1 packet yeast, and 2 tbsp sugar in a mixing bowl; let sit 5 minutes until foamy.",
                "Stir in 1 egg and 1 tsp salt, then gradually add approx. 5 cups (5 x 200 ml) flour while kneading into a soft dough.",
                "Once the dough comes together, work in 2 tbsp softened butter and knead for 5-6 minutes until smooth, supple, and elastic.",
                "Cover the bowl with plastic wrap or a clean towel and let rise in a warm spot for 45-60 minutes until doubled in size.",
                "Gently deflate the dough, divide into 8-10 equal balls, arrange spaced apart on a parchment-lined baking sheet, and proof for 20-25 minutes.",
                "Lightly brush the tops with 1 beaten egg without deflating the buns, then sprinkle with sesame seeds.",
                "Bake in a preheated 200°C conventional (non-fan, top-and-bottom heat) oven for 15-20 minutes until golden brown. Cover with a clean towel for 5-10 minutes after baking to keep the crust soft."
            ],
            "safety_notes": [
                "Baking at 200°C conventional (non-fan, top-and-bottom heat) gives the best rise and softest crumb.",
                "If you have dairy or sesame restrictions, click Adapt with AI for a sparkling-water/dairy-free and sesame-free version."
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
-- 3. KARAMELLİ TRİLEÇE TATLISI / CARAMEL TRİLEÇE DESSERT
-- ----------------------------------------------------------------------------
INSERT INTO recipes (id, title_key, recipe_type, image_url, tag_keys, conflicting_allergens, base_recipe_json)
VALUES (
    'classic_trilece_004',
    'RECIPES.CLASSIC_TRILECE',
    'classic',
    'https://i.nefisyemektarifleri.com/2018/05/07/trilece-tarifi-tam-kivaminda.jpeg',
    ARRAY['RECIPES.TAGS.CLASSIC', 'RECIPES.TAGS.DESSERT', 'RECIPES.TAGS.CONTAINS_DAIRY', 'RECIPES.TAGS.CONTAINS_GLUTEN', 'RECIPES.TAGS.CONTAINS_EGG'],
    ARRAY['gluten_free', 'dairy_free', 'no_egg'],
    '{
        "servings": 8,
        "prep_time_min": 55,
        "source_url": "https://www.nefisyemektarifleri.com/video/trilece-tatlisi-videolu-anlatim/",
        "source_label": "Nefis Yemek Tarifleri",
        "source_note_tr": "Bu tarif, diyet profilinize göre güvenle uyarlanmak amacıyla Nefis Yemek Tarifleri kaynağından alınmıştır; tarafımızca defalarca denenip severek yapılan klasik bir reçetedir.",
        "source_note_en": "This recipe is referenced from Nefis Yemek Tarifleri for safe dietary adaptation; it is a classic recipe that has been tried many times and loved.",
        "ingredients": [
            {"item": "Yumurta", "amount": "5 adet", "allergen_flag": "no_egg", "note": "Keki için"},
            {"item": "Toz Şeker", "amount": "1 su bardağından 1 parmak eksik (~175 ml)", "allergen_flag": null, "note": "Keki için"},
            {"item": "Buğday Unu", "amount": "1,5 su bardağı (300 ml / ~180 g)", "allergen_flag": "gluten_free", "note": "Keki için"},
            {"item": "Kabartma Tozu", "amount": "1 paket", "allergen_flag": null, "note": "Keki için"},
            {"item": "Vanilya", "amount": "1 paket", "allergen_flag": null, "note": "Keki için"},
            {"item": "İnek Sütü", "amount": "3,5 su bardağı (700 ml)", "allergen_flag": "dairy_free", "note": "Sütlü sosu için"},
            {"item": "Toz Şeker", "amount": "3 yemek kaşığı (45 ml)", "allergen_flag": null, "note": "Sütlü sosu için"},
            {"item": "Sıvı Krema", "amount": "200 g", "allergen_flag": "dairy_free", "note": "Sütlü sosu için"},
            {"item": "Toz Şeker", "amount": "1 çay bardağı (125 ml)", "allergen_flag": null, "note": "Karamel sosu için"},
            {"item": "Tereyağı", "amount": "1 yemek kaşığı (15 g)", "allergen_flag": "dairy_free", "note": "Karamel sosu için"},
            {"item": "Sıvı Krema", "amount": "200 g", "allergen_flag": "dairy_free", "note": "Karamel sosu için"},
            {"item": "Krem Şanti", "amount": "1 paket", "allergen_flag": "dairy_free", "note": "Üzeri için"}
        ],
        "steps": [
            "Karıştırma kabına yumurta ve toz şekeri alıp boza kıvamına gelene kadar iyice çırpın.",
            "Un, kabartma tozu ve vanilyayı ekleyip spatula ile alttan üste doğru nazikçe karıştırarak yağlı kağıt serili fırın kabına dökün.",
            "170°C önceden ısıtılmış fırında 10 dakika, ardından ısıyı 150°C’ye düşürerek yaklaşık 30 dakika pişirin.",
            "Sütlü sosu için uygun bir kapta süt, toz şeker ve 200 g sıvı kremayı çırpıp buzdolabında bekletin.",
            "Karamel sosu için tavaya şekeri alıp orta ateşte sürekli karıştırarak erimesini sağlayın.",
            "Şeker açık karamel rengi alınca 1 yemek kaşığı tereyağını ekleyip tamamen eriyene kadar karıştırın.",
            "200 g sıvı kremayı da ekleyip sos pürüzsüz kıvam alana kadar kısık ateşte kısa süre karıştırarak pişirin ve ılınmaya bırakın.",
            "Ilımış olan keki ters çevirip yağlı kağıdı çıkarın ve üzerini çatalla delin.",
            "Buzdolabında bekleyen soğuk sütlü şerbeti kekin her yerine eşit şekilde dökün.",
            "1 paket köpürtülmüş krem şantiden süsleme için bir miktar ayırıp kalanını kekin üzerine düzgünce yayın.",
            "Ilımış olan karamel sosunu krem şantinin üzerine dikkatlice döküp yayın.",
            "Ayırdığınız krem şanti ile şeritler çizip kürdan yardımıyla klasik trileçe desenini verin.",
            "Buzdolabında 5-6 saat dinlendirdikten sonra dilimleyerek servis edin."
        ],
        "en": {
            "ingredients": [
                {"item": "Eggs", "amount": "5 large", "allergen_flag": "no_egg", "note": "For the sponge cake"},
                {"item": "Granulated Sugar", "amount": "Scant 1 cup (~175 ml)", "allergen_flag": null, "note": "For the sponge cake"},
                {"item": "Wheat Flour", "amount": "1.5 cups (300 ml / ~180 g)", "allergen_flag": "gluten_free", "note": "For the sponge cake"},
                {"item": "Baking Powder", "amount": "1 packet (10 g)", "allergen_flag": null, "note": "For the sponge cake"},
                {"item": "Vanilla Sugar / Extract", "amount": "1 packet (5 g)", "allergen_flag": null, "note": "For the sponge cake"},
                {"item": "Cow Milk", "amount": "3.5 cups (700 ml)", "allergen_flag": "dairy_free", "note": "For the milk soak"},
                {"item": "Granulated Sugar", "amount": "3 tbsp (45 ml)", "allergen_flag": null, "note": "For the milk soak"},
                {"item": "Heavy Liquid Cream", "amount": "200 g", "allergen_flag": "dairy_free", "note": "For the milk soak"},
                {"item": "Granulated Sugar", "amount": "1 tea glass (125 ml)", "allergen_flag": null, "note": "For the caramel sauce"},
                {"item": "Butter", "amount": "1 tbsp (15 g)", "allergen_flag": "dairy_free", "note": "For the caramel sauce"},
                {"item": "Heavy Liquid Cream", "amount": "200 g", "allergen_flag": "dairy_free", "note": "For the caramel sauce"},
                {"item": "Whipped Cream Topping", "amount": "1 packet", "allergen_flag": "dairy_free", "note": "For the topping"}
            ],
            "steps": [
                "Beat eggs and sugar in a mixing bowl until thick, pale, and ribbon-like.",
                "Add flour, baking powder, and vanilla; gently fold from bottom to top with a spatula and pour into a parchment-lined baking dish.",
                "Bake in a preheated 170°C oven for 10 minutes, then lower to 150°C and bake for about 30 more minutes.",
                "For the milk soak, whisk milk, 3 tbsp sugar, and 200 g liquid cream together and chill in the refrigerator.",
                "For the caramel sauce, melt 125 ml sugar in a pan over medium heat, stirring constantly.",
                "Once the melted sugar turns light amber, stir in 1 tbsp butter until fully melted.",
                "Add 200 g heavy cream and cook briefly over low heat while stirring until smooth and glossy; let cool until lukewarm.",
                "Flip the cooled sponge cake onto a tray, peel off the parchment paper, and prick holes all over with a fork.",
                "Pour the chilled milk mixture evenly over the entire sponge cake.",
                "Set aside a small amount of whipped cream for piping; spread the rest evenly over the soaked cake.",
                "Carefully pour and smooth the lukewarm caramel sauce over the whipped cream layer.",
                "Pipe thin lines with the reserved whipped cream and drag a toothpick across to create the classic feathered Trileçe pattern.",
                "Chill in the refrigerator for 5-6 hours before slicing and serving."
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
-- 4. PIRASALI PİRİNÇ PİLAVI / LEEK & CARROT RICE PILAF
-- ----------------------------------------------------------------------------
INSERT INTO recipes (id, title_key, recipe_type, image_url, tag_keys, conflicting_allergens, base_recipe_json)
VALUES (
    'classic_leek_pilaf_005',
    'RECIPES.CLASSIC_LEEK_PILAF',
    'classic',
    'https://i.nefisyemektarifleri.com/2020/03/09/pirasali-pirinc-pilavi-4.jpg',
    ARRAY['RECIPES.TAGS.CLASSIC', 'RECIPES.TAGS.MAIN_DISH', 'ALLERGENS.GLUTEN_FREE', 'RECIPES.TAGS.CONTAINS_DAIRY'],
    ARRAY['dairy_free', 'no_allium'],
    '{
        "servings": 4,
        "prep_time_min": 35,
        "source_url": "https://www.nefisyemektarifleri.com/pirasali-pirinc-pilavi/",
        "source_label": "Nefis Yemek Tarifleri",
        "source_note_tr": "Hacer Müslümoğlu sayesinde tanışıp özellikle histamin diyeti sürecinde öğünlerimi şenlendiren çok sevdiğim bir tarif. Diyet profilinize göre güvenle uyarlanmak amacıyla Nefis Yemek Tarifleri kaynağından referans alınmıştır.",
        "source_note_en": "A beloved recipe discovered thanks to Hacer Müslümoğlu that brightened meals especially during a low-histamine diet journey. Referenced from Nefis Yemek Tarifleri for safe dietary adaptation.",
        "ingredients": [
            {"item": "Sıvı Yağ", "amount": "5 yemek kaşığı (75 ml)", "allergen_flag": null},
            {"item": "Pırasa", "amount": "3 adet", "allergen_flag": "no_allium", "note": "Daire şeklinde doğranmış"},
            {"item": "Havuç", "amount": "2 adet", "allergen_flag": null, "note": "Yarım ay şeklinde doğranmış"},
            {"item": "Tereyağı", "amount": "1 yemek kaşığı (15 g)", "allergen_flag": "dairy_free"},
            {"item": "Pirinç", "amount": "2 su bardağı (400 ml / ~360 g)", "allergen_flag": null, "note": "Ilık suda 15 dk bekletilip yıkanmış"},
            {"item": "Tuz", "amount": "Damak tadına göre (~1 tatlı kaşığı)", "allergen_flag": null},
            {"item": "Sıcak Su", "amount": "3,5 su bardağı (700 ml)", "allergen_flag": null}
        ],
        "steps": [
            "Uygun bir tencereye 5 yemek kaşığı (75 ml) sıvı yağı alın; daire şeklinde doğrayıp yıkadığınız pırasaları ve yarım ay şeklinde doğradığınız havuçları ekleyerek kavurmaya başlayın.",
            "Güzelce kavrulan sebzelerin üzerine 1 yemek kaşığı (15 g) tereyağını ilave edin ve eriyene kadar kavurmaya devam edin.",
            "Yağ eridikten sonra önceden ılık suda 15 dakika bekletip güzelce yıkadığınız 2 su bardağı (400 ml) pirinci tencereye ekleyin.",
            "Pirinçler tane tane olana kadar kavurma işlemine devam edin.",
            "Birkaç dakika kavrulduktan sonra yeteri kadar tuz ve 3,5 su bardağı (700 ml) sıcak suyu ekleyip karıştırın.",
            "Tencerenin kapağını kapatarak pilavın üzeri göz göz olana kadar orta ateşte, göz göz olmaya başladıktan sonra kısık ateşte pişirmeye devam edin.",
            "Pirinçler yumuşayıp suyunu çektikten sonra ocağı kapatın, tencerenin üzerine kağıt havlu örterek kapağını kapatın ve pilavı 10-15 dakika dinlenmeye bırakın.",
            "Yeterince dinlenen pilavı nazikçe karıştırarak servis edin."
        ],
        "en": {
            "ingredients": [
                {"item": "Vegetable / Olive Oil", "amount": "5 tbsp (75 ml)", "allergen_flag": null},
                {"item": "Leeks", "amount": "3 stalks", "allergen_flag": "no_allium", "note": "Washed and sliced into rounds"},
                {"item": "Carrots", "amount": "2 medium", "allergen_flag": null, "note": "Sliced into half-moons"},
                {"item": "Butter", "amount": "1 tbsp (15 g)", "allergen_flag": "dairy_free"},
                {"item": "White Rice", "amount": "2 cups (400 ml / ~360 g)", "allergen_flag": null, "note": "Soaked in warm water for 15 min and rinsed well"},
                {"item": "Salt", "amount": "To taste (~1 tsp)", "allergen_flag": null},
                {"item": "Hot Water", "amount": "3.5 cups (700 ml)", "allergen_flag": null}
            ],
            "steps": [
                "Heat 5 tbsp (75 ml) oil in a wide pilaf pot; add the round-sliced leeks and half-moon carrots and sauté until tender.",
                "Add 1 tbsp (15 g) butter over the sautéed vegetables and continue cooking until melted.",
                "Stir in 2 cups (400 ml) rice that has been soaked in warm water for 15 minutes and thoroughly rinsed.",
                "Toast the rice gently for a few minutes until the grains turn glossy and separate cleanly.",
                "Add salt to taste and pour in 3.5 cups (700 ml) hot water; stir gently.",
                "Cover with a lid and cook over medium heat until steam holes form on the surface, then reduce to low heat until all liquid is absorbed.",
                "Turn off the heat, place a paper towel between the pot and the lid, and let the pilaf steam and rest for 10-15 minutes.",
                "Fluff gently with a fork or spoon and serve warm."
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
-- 5. IKEA STİLİ İSVEÇ KÖFTESİ / IKEA-STYLE SWEDISH MEATBALLS
-- ----------------------------------------------------------------------------
INSERT INTO recipes (id, title_key, recipe_type, image_url, tag_keys, conflicting_allergens, base_recipe_json)
VALUES (
    'classic_ikea_meatballs_006',
    'RECIPES.CLASSIC_IKEA_MEATBALLS',
    'classic',
    'https://image-ikea.mncdn.com/urunler/2000_2000/IFB96004.jpg',
    ARRAY['RECIPES.TAGS.CLASSIC', 'RECIPES.TAGS.MAIN_DISH', 'ALLERGENS.DAIRY_FREE', 'ALLERGENS.NO_TOMATO', 'RECIPES.TAGS.HIGH_PROTEIN'],
    ARRAY['no_red_meat', 'no_egg', 'no_allium', 'gluten_free', 'no_soy', 'no_mustard_seed', 'no_pepper'],
    '{
        "servings": 4,
        "prep_time_min": 40,
        "source_url": null,
        "source_label": "Gemini AI — SmartRecipe Özel Harman",
        "source_note_tr": "Gemini ile geliştirilip mutfakta denenerek çok beğenilen iki IKEA stili İsveç köftesi reçetesinin en iyi tekniklerinin birleşimidir (klasik pürüzsüz meyane dokusu ile haşlanmış patates/mısır nişastası kullanan alerji dostu yaklaşım harmanlanmıştır; domates ve süt ürünü içermez, muskat bulunmadığında da yenibahar ile o karakteristik IKEA lezzetini yakalar).",
        "source_note_en": "A curated blend of the best techniques from two kitchen-tested, Gemini-crafted IKEA-style Swedish Meatballs recipes—uniting a classic velvety roux sauce with an allergy-friendly boiled-potato and cornstarch option. Naturally dairy-free and tomato-free, with allspice delivering the signature flavor even without nutmeg.",
        "ingredients": [
            {"item": "Kıyma (250 g dana + 250 g kuzu karışık veya orta yağlı dana)", "amount": "500 g", "allergen_flag": "no_red_meat", "note": "Köfte harcı için — karışık kıyma daha yumuşak doku verir"},
            {"item": "Kuru Soğan", "amount": "1 küçük boy", "allergen_flag": "no_allium", "note": "Köfte harcı için — çok ince rendelenip suyu sıkılmış veya az yağda kavrulmuş"},
            {"item": "Sarımsak", "amount": "1 diş", "allergen_flag": "no_allium", "note": "Köfte harcı için — ezilmiş (isteğe bağlı)"},
            {"item": "Yumurta", "amount": "1 adet", "allergen_flag": "no_egg", "note": "Köfte harcı için"},
            {"item": "Klasik Galeta Unu / Panko (veya glütensiz alternatif: 1 adet haşlanmış ezilmiş orta boy patates)", "amount": "4 yemek kaşığı (60 ml)", "allergen_flag": "gluten_free", "note": "Köfte bağlayıcı — glütensiz ve ekstra yumuşak doku için haşlanmış patates kullanabilirsiniz"},
            {"item": "Et Suyu (galeta unu kullanıyorsanız nemlendirmek için)", "amount": "3-4 yemek kaşığı (45-60 ml)", "allergen_flag": null, "note": "Köfte harcı için — köftelerin kurumasını önler"},
            {"item": "Yenibahar (Allspice)", "amount": "1/4 çay kaşığı", "allergen_flag": null, "note": "İmza IKEA aroması (isteğe bağlı bir tutam muskat eklenebilir, yoksa atlanabilir)"},
            {"item": "Tuz ve Taze Çekilmiş Karabiber", "amount": "1 çay kaşığı tuz, 1/2 çay kaşığı karabiber", "allergen_flag": "no_pepper", "note": "Köfte harcı için"},
            {"item": "Zeytinyağı", "amount": "2 yemek kaşığı (30 ml)", "allergen_flag": null, "note": "Köfteleri mühürlemek için"},
            {"item": "Zeytinyağı veya Bitkisel Tereyağı", "amount": "2 yemek kaşığı (30 ml)", "allergen_flag": null, "note": "İkonik kahverengi sos için"},
            {"item": "Buğday Unu (veya glütensiz sos için 2 yemek kaşığı mısır nişastası / pirinç unu)", "amount": "2 yemek kaşığı (30 ml)", "allergen_flag": "gluten_free", "note": "Sos bağlayıcı (meyane)"},
            {"item": "Sıcak Kaliteli Et Suyu", "amount": "2 su bardağı (400 ml)", "allergen_flag": null, "note": "İkonik kahverengi sos için"},
            {"item": "Yemeklik Yoğun Hindistan Cevizi Sütü veya Şekersiz Barista Badem Sütü (alternatif: patates haşlama suyu)", "amount": "1/2 su bardağı (100 ml)", "allergen_flag": null, "note": "Süt ürünsüz kremsi doku için"},
            {"item": "Soya Sosu (glütensiz beslenmede Tamari)", "amount": "1 tatlı kaşığı (5 ml)", "allergen_flag": "no_soy", "note": "Zengin kahverengi renk ve umami derinliği için"},
            {"item": "Dijon Hardalı", "amount": "1 çay kaşığı (5 ml)", "allergen_flag": "no_mustard_seed", "note": "Sosa dengeli keskinlik verir (etiketten glüten kontrolü yapın)"}
        ],
        "steps": [
            "Bağlayıcıyı hazırlayın: Galeta unu/panko kullanıyorsanız 3-4 yemek kaşığı (45-60 ml) et suyu ile ıslatıp 2-3 dakika kabarmaya bırakın. Glütensiz ve ekstra yumuşak versiyon için bunun yerine 1 adet haşlanmış patatesi pürüzsüzce ezin.",
            "Geniş bir kapta kıymayı, ince rendelenip suyu sıkılmış (veya az yağda yumuşatılmış) soğanı, ezilmiş sarımsağı, yumurtayı, bağlayıcıyı, yenibaharı (varsa bir tutam muskat), tuzu ve karabiberi birleştirip lifleri aşırı ezmeden nazikçe yoğurun.",
            "Harçtan ceviz büyüklüğünde parçalar koparıp pürüzsüz mini IKEA topları yuvarlayın. Vaktiniz varsa buzdolabında 15 dakika dinlendirin; pişerken şekilleri kusursuz kalır.",
            "Geniş bir tavada 2 yemek kaşığı (30 ml) zeytinyağını ısıtın. Köfteleri çevirerek her tarafı altın kahverengi olana kadar 6-8 dakika mühürleyip ayrı bir tabağa alın; tavadaki lezzetli et tortularını sakın dökmeyin.",
            "Aynı tavaya 2 yemek kaşığı (30 ml) zeytinyağı veya bitkisel tereyağı ekleyip 2 yemek kaşığı (30 ml) unu (glütensiz versiyonda mısır nişastasını) kokusu çıkıp hafifçe renk alana kadar 1-2 dakika kavurarak meyaneyi hazırlayın.",
            "2 su bardağı (400 ml) sıcak et suyunu çırpma teliyle sürekli karıştırarak azar azar dökün ki sos tamamen pürüzsüz bağlansın ve topaklanmasın.",
            "Sos koyulaşmaya başlayınca soya sosunu (veya tamariyi), Dijon hardalını ve kremsi etki için 1/2 su bardağı (100 ml) yoğun hindistan cevizi sütünü / şekersiz badem sütünü (veya patates haşlama suyunu) ekleyip kısık ateşte 2-3 dakika kadifemsi kıvam alana kadar karıştırın.",
            "Mühürlediğiniz köfteleri sıcak sosun içine geri bırakın; kapağı aralık şekilde kısık ateşte 3-4 dakika birlikte tıkırdatarak sosun tüm aromasını çekmesini sağlayın.",
            "Yanında et suyu ve zeytinyağı ile ezilmiş patates püresi, kornişon turşu ve tatlı-tuzlu IKEA dengesi için kızılcık marmelatı veya vişne reçeli ile sıcak servis edin."
        ],
        "safety_notes": [
            "Tarif doğal olarak süt ürünü ve domates içermez.",
            "Glütensiz uyarlama için galeta unu yerine haşlanmış patates, buğday unu yerine mısır nişastası ve klasik soya sosu yerine glütensiz tamari kullanabilirsiniz.",
            "Hardal ve bitkisel süt etiketlerinde ilave şeker ve çapraz bulaşma uyarısını kontrol edin."
        ],
        "en": {
            "ingredients": [
                {"item": "Ground Meat (250 g beef + 250 g lamb blend, or medium-fat ground beef)", "amount": "500 g", "allergen_flag": "no_red_meat", "note": "For meatballs — a beef/lamb blend gives extra tenderness"},
                {"item": "Yellow Onion", "amount": "1 small", "allergen_flag": "no_allium", "note": "Finely grated & squeezed dry, or lightly sautéed"},
                {"item": "Garlic", "amount": "1 clove", "allergen_flag": "no_allium", "note": "Minced (optional)"},
                {"item": "Egg", "amount": "1 large", "allergen_flag": "no_egg", "note": "For meatballs"},
                {"item": "Breadcrumbs / Panko (or gluten-free option: 1 medium boiled & mashed potato)", "amount": "4 tbsp (60 ml)", "allergen_flag": "gluten_free", "note": "Binder — use mashed boiled potato for a gluten-free, ultra-tender texture"},
                {"item": "Beef Broth (to moisten breadcrumbs)", "amount": "3-4 tbsp (45-60 ml)", "allergen_flag": null, "note": "Keeps meatballs moist while cooking"},
                {"item": "Ground Allspice", "amount": "1/4 tsp", "allergen_flag": null, "note": "Signature IKEA aroma (a pinch of nutmeg is optional)"},
                {"item": "Salt & Freshly Ground Black Pepper", "amount": "1 tsp salt, 1/2 tsp pepper", "allergen_flag": "no_pepper", "note": "For meatballs"},
                {"item": "Olive Oil", "amount": "2 tbsp (30 ml)", "allergen_flag": null, "note": "For searing the meatballs"},
                {"item": "Olive Oil or Plant-Based Butter", "amount": "2 tbsp (30 ml)", "allergen_flag": null, "note": "For the iconic brown gravy"},
                {"item": "Wheat Flour (or 2 tbsp cornstarch / rice flour for gluten-free)", "amount": "2 tbsp (30 ml)", "allergen_flag": "gluten_free", "note": "Sauce thickener (roux)"},
                {"item": "Hot Rich Beef Broth", "amount": "2 cups (400 ml)", "allergen_flag": null, "note": "For the iconic brown gravy"},
                {"item": "Full-Fat Culinary Coconut Milk or Unsweetened Barista Almond Milk (alt: potato cooking water)", "amount": "1/2 cup (100 ml)", "allergen_flag": null, "note": "Creates velvety dairy-free creaminess"},
                {"item": "Soy Sauce (use Gluten-Free Tamari for GF)", "amount": "1 tsp (5 ml)", "allergen_flag": "no_soy", "note": "Adds deep brown color and umami richness"},
                {"item": "Dijon Mustard", "amount": "1 tsp (5 ml)", "allergen_flag": "no_mustard_seed", "note": "Balances richness (check label for gluten)"}
            ],
            "steps": [
                "Prepare the binder: If using breadcrumbs/panko, soak with 3-4 tbsp (45-60 ml) beef broth for 2-3 minutes. For the gluten-free, ultra-soft version, mash 1 boiled medium potato until smooth instead.",
                "In a large bowl, gently mix ground meat, onion, garlic, egg, binder, allspice (plus optional pinch of nutmeg), salt, and pepper without overworking the meat.",
                "Roll into smooth, walnut-sized mini meatballs. Chill in the fridge for 15 minutes if time allows so they hold their shape perfectly.",
                "Heat 2 tbsp (30 ml) olive oil in a wide skillet. Sear meatballs, turning evenly for 6-8 minutes until golden brown all over. Transfer to a plate and keep all the flavorful browned bits in the pan.",
                "Add 2 tbsp (30 ml) olive oil or plant butter to the same pan and whisk in 2 tbsp (30 ml) flour (or cornstarch for GF) for 1-2 minutes until fragrant and lightly toasted.",
                "Gradually pour in 2 cups (400 ml) hot beef broth while whisking continuously so the gravy thickens smoothly with zero lumps.",
                "Once slightly thickened, stir in soy sauce (or tamari), Dijon mustard, and 1/2 cup (100 ml) coconut/unsweetened almond milk (or potato water). Simmer gently for 2-3 minutes until velvety.",
                "Return the seared meatballs to the warm gravy and simmer partially covered over low heat for 3-4 minutes so they absorb the sauce.",
                "Serve hot alongside broth-and-olive-oil mashed potatoes, sliced pickles, and lingonberry/cranberry or sour cherry jam for the classic sweet-savory IKEA balance."
            ],
            "safety_notes": [
                "Naturally dairy-free and tomato-free.",
                "For a gluten-free version, swap breadcrumbs for boiled mashed potato, wheat flour for cornstarch, and standard soy sauce for gluten-free tamari.",
                "Always check mustard and plant-milk labels for added sugar or cross-contamination."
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
-- 6. ŞU HAMURU (EKLER & PROFİTEROL HAMURU) / CHOUX PASTRY BASE
-- ----------------------------------------------------------------------------
INSERT INTO recipes (id, title_key, recipe_type, image_url, tag_keys, conflicting_allergens, base_recipe_json)
VALUES (
    'classic_choux_pastry_007',
    'RECIPES.CLASSIC_CHOUX_PASTRY',
    'classic',
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ-uN0HRkQVsC5A_LYVPFCFF3zT_gd3tCSGBDuhhg4NHjFxMQ41Z26dLHo&s=10',
    ARRAY['RECIPES.TAGS.CLASSIC', 'RECIPES.TAGS.DESSERT', 'RECIPES.TAGS.PASTRY_BASE', 'RECIPES.TAGS.CONTAINS_DAIRY', 'RECIPES.TAGS.CONTAINS_GLUTEN', 'RECIPES.TAGS.CONTAINS_EGG'],
    ARRAY['gluten_free', 'dairy_free', 'no_egg'],
    '{
        "servings": 12,
        "prep_time_min": 65,
        "source_url": null,
        "source_label": "Lalezar Derneği Etkinliği — Betül Hanım",
        "source_note_tr": "Lalezar Derneği etkinliğinde Betül Hanım tarafından paylaşılan, birçok kez denenip her seferinde kusursuz sonuç veren bir tariftir. Ekler, profiterol ve benzeri hamur tatlılarının ortak temel hamuru (Pâte à Choux) olduğu için tümü için tek baz tarif olarak verilmiştir.",
        "source_note_en": "Shared by Betül Hanım at a Lalezar Association workshop and tried many times with consistently great results. Because Pâte à Choux is the shared base dough for éclairs, profiteroles, and similar pastries, it serves as a single master dough recipe for all of them.",
        "related_recipes": [
            {
                "id": "classic_eclair_cream_008",
                "title_key": "RECIPES.CLASSIC_ECLAIR_CREAM",
                "subtitle_tr": "Bu hamurun içi için aynı etkinlikten eşlikçi dolgu kreması (pastacı kreması)",
                "subtitle_en": "Companion pastry cream filling from the same workshop for éclairs & profiteroles"
            }
        ],
        "ingredients": [
            {"item": "Tereyağı", "amount": "100 g", "allergen_flag": "dairy_free"},
            {"item": "Su", "amount": "1 su bardağı (200 ml)", "allergen_flag": null},
            {"item": "Buğday Unu", "amount": "1 su bardağı (200 ml / ~120 g)", "allergen_flag": "gluten_free"},
            {"item": "Toz Şeker", "amount": "1 tatlı kaşığı (5 g)", "allergen_flag": null},
            {"item": "Tuz", "amount": "1 çimdik (~1 çay kaşığının ucu)", "allergen_flag": null},
            {"item": "Yumurta", "amount": "4 adet", "allergen_flag": "no_egg", "note": "Hamur ılındıktan sonra tek tek eklenecek"}
        ],
        "steps": [
            "100 g tereyağını uygun bir tencerede kısık-orta ateşte tamamen eritin.",
            "Eriyen tereyağının üzerine 1 su bardağı (200 ml) su, 1 tatlı kaşığı toz şeker ve 1 çimdik tuzu ekleyip karışımı kaynatın.",
            "Karışım kaynadığında 1 su bardağı (200 ml) unu ekleyin ve rengi çok dönmeden, helva gibi toparlanıp tencere tabanından ayrılana kadar (2-3 dakika) sürekli karıştırarak kavurun.",
            "Ocağı kapatıp hamuru ayrı bir kaba alın ve ara ara karıştırarak ılınmasını bekleyin (yumurtaların pişmemesi için mutlaka ılınmış olmalıdır).",
            "Ilıyan hamura 4 yumurtayı tek tek ekleyin; her bir yumurtayı hamura tamamen yedirip pürüzsüz, parlak bir kıvam elde edene kadar iyice çırpın.",
            "Hazırladığınız hamuru sıkma torbasına alın; ekler için uzun şeritler, profiterol için ceviz büyüklüğünde toplar halinde yağlı kağıt serili tepsiye aralıklı olarak sıkın.",
            "En iyi pişirme: Önceden ısıtılmış 150°C fanlı fırında 50 dakika pişirin. Pişirme sırasında fırın kapağını açmayın; süre sonunda içi boş, dışı hafif çıtır şu hamurlarınız hazır olacaktır."
        ],
        "safety_notes": [
            "Ekler veya profiterol için içlerini doldurmadan önce hamurların tamamen soğumasını bekleyin.",
            "Pişme sırasında ilk 40 dakika fırın kapağını açmamak hamurların sönmesini engeller."
        ],
        "en": {
            "ingredients": [
                {"item": "Butter", "amount": "100 g", "allergen_flag": "dairy_free"},
                {"item": "Water", "amount": "1 cup (200 ml)", "allergen_flag": null},
                {"item": "Wheat Flour", "amount": "1 cup (200 ml / ~120 g)", "allergen_flag": "gluten_free"},
                {"item": "Granulated Sugar", "amount": "1 tsp (5 g)", "allergen_flag": null},
                {"item": "Salt", "amount": "1 pinch (tip of a tsp)", "allergen_flag": null},
                {"item": "Eggs", "amount": "4 large", "allergen_flag": "no_egg", "note": "Added one at a time after the dough cools slightly"}
            ],
            "steps": [
                "Melt 100 g butter completely in a saucepan over low-medium heat.",
                "Add 1 cup (200 ml) water, 1 tsp sugar, and a pinch of salt; bring the mixture to a rolling boil.",
                "Add 1 cup (200 ml) flour all at once and stir continuously for 2-3 minutes without browning until the dough pulls cleanly away from the pan like halva.",
                "Remove from heat, transfer to a bowl, and let cool until lukewarm while stirring occasionally (so the eggs will not scramble).",
                "Add the 4 eggs one at a time, beating thoroughly after each addition until smooth, glossy, and pipeable.",
                "Transfer to a piping bag and pipe spaced apart onto a parchment-lined baking sheet (long strips for éclairs or walnut-sized rounds for profiteroles).",
                "Best baking setting: Bake in a preheated 150°C fan-assisted (convection) oven for 50 minutes without opening the oven door until puffed, crisp, and hollow inside."
            ],
            "safety_notes": [
                "Let the choux shells cool completely before filling with cream.",
                "Avoid opening the oven door during the first 40 minutes so the shells do not deflate."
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
-- 7. EKLER & PASTACI KREMASI / ÉCLAIR & ALL-PURPOSE PASTRY CREAM
-- ----------------------------------------------------------------------------
INSERT INTO recipes (id, title_key, recipe_type, image_url, tag_keys, conflicting_allergens, base_recipe_json)
VALUES (
    'classic_eclair_cream_008',
    'RECIPES.CLASSIC_ECLAIR_CREAM',
    'classic',
    'https://images.unsplash.com/photo-1587314168485-3236d6710814?auto=format&fit=crop&q=80&w=800',
    ARRAY['RECIPES.TAGS.CLASSIC', 'RECIPES.TAGS.DESSERT', 'RECIPES.TAGS.CREAM_FILLING', 'RECIPES.TAGS.CONTAINS_DAIRY', 'RECIPES.TAGS.CONTAINS_GLUTEN', 'RECIPES.TAGS.CONTAINS_EGG'],
    ARRAY['gluten_free', 'dairy_free', 'no_egg'],
    '{
        "servings": 12,
        "prep_time_min": 15,
        "source_url": null,
        "source_label": "Lalezar Derneği Etkinliği — Betül Hanım",
        "source_note_tr": "Lalezar Derneği etkinliğinde Betül Hanım tarafından şu hamuru ile birlikte paylaşılan, hem ekler ve profiterol dolgusu hem de pasta, tart ve kup tatlıları için çok amaçlı pastacı kreması olarak kullanılabilen pratik ve ipeksi bir krema tarifidir.",
        "source_note_en": "Shared by Betül Hanım alongside the choux pastry at the Lalezar Association workshop. This silky cream works both as an éclair/profiterole filling and as a versatile pastry cream for cakes, tarts, and desserts.",
        "related_recipes": [
            {
                "id": "classic_choux_pastry_007",
                "title_key": "RECIPES.CLASSIC_CHOUX_PASTRY",
                "subtitle_tr": "Bu kremayla doldurabileceğiniz aynı etkinlikten Ekler & Profiterol Şu Hamuru",
                "subtitle_en": "Choux pastry base from the same workshop to pair with this cream"
            }
        ],
        "ingredients": [
            {"item": "Süt", "amount": "3 su bardağı (600 ml)", "allergen_flag": "dairy_free"},
            {"item": "Buğday Unu", "amount": "3 yemek kaşığı (45 ml)", "allergen_flag": "gluten_free"},
            {"item": "Nişasta (mısır veya buğday)", "amount": "3 yemek kaşığı (45 ml)", "allergen_flag": null},
            {"item": "Toz Şeker", "amount": "1 çay kaşığı (5 g)", "allergen_flag": null},
            {"item": "Yumurta", "amount": "1 adet", "allergen_flag": "no_egg"},
            {"item": "Tereyağı", "amount": "1 yemek kaşığı (15 g)", "allergen_flag": "dairy_free", "note": "Krema piştikten sonra sıcakken eklenecek"},
            {"item": "Vanilin", "amount": "1 paket", "allergen_flag": null, "note": "Krema piştikten sonra sıcakken eklenecek"}
        ],
        "steps": [
            "Tereyağı ve vanilin hariç tüm malzemeleri (3 su bardağı / 600 ml süt, 3 yemek kaşığı un, 3 yemek kaşığı nişasta, 1 çay kaşığı toz şeker ve 1 yumurta) bir tencereye alıp ocağı açmadan önce çırpma teliyle pürüzsüz olana kadar karıştırın.",
            "Orta ateşte sürekli karıştırarak krema koyulaşıp göz göz kaynayana kadar pişirin.",
            "Krema kaynayıp kıvam aldığında ocağı kapatın; sıcakken 1 yemek kaşığı (15 g) tereyağını ve 1 paket vanilini ekleyip pürüzsüz ve parlak olana kadar iyice çırpın.",
            "Üzerinin kabuk bağlamaması için kremaya temas edecek şekilde streç film örtüp oda sıcaklığına getirin, ardından buzdolabında soğutun.",
            "Soğuyan kremayı mikserle 1 dakika çırpıp pürüzsüzleştirdikten sonra ekler, profiterol veya pastacı kreması gerektiren tüm tatlılarda kullanabilirsiniz."
        ],
        "appliance_tips": [
            {
                "appliance": "Thermomix",
                "instruction": "Etkinlik notundaki orijinal Thermomix ayarıyla (90°C / 7 dk / Hız 4) sıfır topaklanma ile hazırlanır.",
                "steps": [
                    "Karıştırma kabına 3 su bardağı (600 ml) süt, 3 yemek kaşığı un, 3 yemek kaşığı nişasta, 1 çay kaşığı toz şeker ve 1 yumurtayı alın.",
                    "7 dk / 90°C / Hız 4 ayarında krema koyulaşana kadar pişirin.",
                    "Süre tamamlandığında 1 yemek kaşığı (15 g) tereyağı ve 1 paket vanilini ekleyip 20 sn / Hız 4 ayarında pürüzsüzleşene kadar karıştırın.",
                    "Kremayı kaba alıp üzerine değecek şekilde streç filmle kapatarak soğutun."
                ]
            }
        ],
        "safety_notes": [
            "Bu krema yalnızca ekler/profiterol için değil; yaş pasta, tart, magnolia ve kup tatlılarında pastacı kreması olarak da kullanılabilir."
        ],
        "en": {
            "ingredients": [
                {"item": "Milk", "amount": "3 cups (600 ml)", "allergen_flag": "dairy_free"},
                {"item": "Wheat Flour", "amount": "3 tbsp (45 ml)", "allergen_flag": "gluten_free"},
                {"item": "Starch (cornstarch or wheat starch)", "amount": "3 tbsp (45 ml)", "allergen_flag": null},
                {"item": "Granulated Sugar", "amount": "1 tsp (5 g)", "allergen_flag": null},
                {"item": "Egg", "amount": "1 large", "allergen_flag": "no_egg"},
                {"item": "Butter", "amount": "1 tbsp (15 g)", "allergen_flag": "dairy_free", "note": "Stirred in hot right after cooking"},
                {"item": "Vanilla Sugar / Vanillin", "amount": "1 packet (5 g)", "allergen_flag": null, "note": "Stirred in hot right after cooking"}
            ],
            "steps": [
                "Whisk 3 cups (600 ml) milk, 3 tbsp flour, 3 tbsp starch, 1 tsp sugar, and 1 egg in a saucepan off the heat until completely smooth.",
                "Cook over medium heat, whisking continuously until the pastry cream thickens and gently bubbles.",
                "Remove from heat immediately; whisk in 1 tbsp (15 g) butter and 1 packet vanillin while hot until silky and glossy.",
                "Press plastic wrap directly onto the surface of the cream to prevent a skin from forming; cool to room temperature, then chill in the fridge.",
                "Whip briefly with a mixer once chilled for a silky finish, then pipe into éclairs, profiteroles, tarts, or layered cakes."
            ],
            "appliance_tips": [
                {
                    "appliance": "Thermomix",
                    "instruction": "Prepared lump-free using the original workshop Thermomix setting (90°C / 7 min / Speed 4).",
                    "steps": [
                        "Add 3 cups (600 ml) milk, 3 tbsp flour, 3 tbsp starch, 1 tsp sugar, and 1 egg to the mixing bowl.",
                        "Cook for 7 min / 90°C / Speed 4 until thickened and smooth.",
                        "Add 1 tbsp (15 g) butter and 1 packet vanillin, then blend for 20 sec / Speed 4 until fully incorporated.",
                        "Transfer to a bowl, cover directly with plastic wrap touching the surface, and chill before piping."
                    ]
                }
            ],
            "safety_notes": [
                "Beyond éclairs and profiteroles, this cream works wonderfully as an all-purpose pastry cream for layer cakes, fruit tarts, and dessert cups."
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
