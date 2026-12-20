-- ============================================================================
-- PROJECT: SmartRecipeAssistant
-- FILE: 03_expand_allergens.sql
-- DESCRIPTION: Idempotent dietary_restrictions lookup seed covering all
--              requested categories/items, prior custom exclusions, and 'other'.
-- ============================================================================

INSERT INTO dietary_restrictions (code, i18n_key, description)
VALUES
    -- Existing core codes (kept compatible)
    ('gluten_free', 'ALLERGENS.GLUTEN_FREE', 'Excludes wheat and gluten-containing grains.'),
    ('dairy_free', 'ALLERGENS.DAIRY_FREE', 'Excludes cow milk and dairy products.'),
    ('no_tomato', 'ALLERGENS.NO_TOMATO', 'Excludes fresh tomatoes, paste, and tomato sauces.'),
    ('no_mint', 'ALLERGENS.NO_MINT', 'Excludes fresh or dried mint and mint flavoring.'),

    -- 1. Süt, Yumurta ve Hayvansal Gıdalar
    ('no_cow_milk', 'ALLERGENS.NO_COW_MILK', 'Excludes cow milk and dairy products.'),
    ('no_milk_cheese_ok', 'ALLERGENS.NO_MILK_CHEESE_OK', 'Excludes all dairy products (milk, yogurt, cream, butter, kefir), while cheese and cheese derivatives are tolerated and allowed.'),
    ('no_goat_sheep_milk', 'ALLERGENS.NO_GOAT_SHEEP_MILK', 'Excludes goat milk, sheep milk, and their products.'),
    ('no_egg', 'ALLERGENS.NO_EGG', 'Excludes eggs, especially egg white and egg derivatives.'),
    ('no_red_meat', 'ALLERGENS.NO_RED_MEAT', 'Excludes beef, lamb, pork, and other red meats.'),
    ('no_poultry', 'ALLERGENS.NO_POULTRY', 'Excludes chicken, turkey, and other poultry meats.'),
    ('no_animal_gelatin', 'ALLERGENS.NO_ANIMAL_GELATIN', 'Excludes animal-derived gelatin.'),

    -- 2. Kuruyemişler ve Yer Fıstığı
    ('no_peanut', 'ALLERGENS.NO_PEANUT', 'Excludes peanuts and peanut products.'),
    ('no_hazelnut', 'ALLERGENS.NO_HAZELNUT', 'Excludes hazelnuts and hazelnut products.'),
    ('no_walnut', 'ALLERGENS.NO_WALNUT', 'Excludes walnuts.'),
    ('no_almond', 'ALLERGENS.NO_ALMOND', 'Excludes almonds.'),
    ('no_cashew', 'ALLERGENS.NO_CASHEW', 'Excludes cashews.'),
    ('no_pistachio', 'ALLERGENS.NO_PISTACHIO', 'Excludes pistachios.'),
    ('no_pecan', 'ALLERGENS.NO_PECAN', 'Excludes pecans.'),
    ('no_brazil_nut', 'ALLERGENS.NO_BRAZIL_NUT', 'Excludes Brazil nuts.'),
    ('no_macadamia', 'ALLERGENS.NO_MACADAMIA', 'Excludes macadamia nuts.'),
    ('no_pine_nut', 'ALLERGENS.NO_PINE_NUT', 'Excludes pine nuts.'),
    ('no_chestnut', 'ALLERGENS.NO_CHESTNUT', 'Excludes chestnuts.'),
    ('no_coconut', 'ALLERGENS.NO_COCONUT', 'Excludes coconut and coconut derivatives.'),

    -- 3. Tahıllar ve Baklagiller
    ('no_wheat_gluten', 'ALLERGENS.NO_WHEAT_GLUTEN', 'Excludes wheat and gluten.'),
    ('no_barley', 'ALLERGENS.NO_BARLEY', 'Excludes barley.'),
    ('no_rye', 'ALLERGENS.NO_RYE', 'Excludes rye.'),
    ('no_oat', 'ALLERGENS.NO_OAT', 'Excludes oats.'),
    ('no_corn', 'ALLERGENS.NO_CORN', 'Excludes corn and corn products.'),
    ('no_buckwheat', 'ALLERGENS.NO_BUCKWHEAT', 'Excludes buckwheat.'),
    ('no_soy', 'ALLERGENS.NO_SOY', 'Excludes soybeans and soy products.'),
    ('no_lupin', 'ALLERGENS.NO_LUPIN', 'Excludes lupin (acı bakla).'),
    ('no_chickpea', 'ALLERGENS.NO_CHICKPEA', 'Excludes chickpeas and chickpea products.'),
    ('no_lentil', 'ALLERGENS.NO_LENTIL', 'Excludes lentils.'),
    ('no_pea', 'ALLERGENS.NO_PEA', 'Excludes peas and pea products.'),

    -- 4. Deniz Ürünleri
    ('no_fish', 'ALLERGENS.NO_FISH', 'Excludes fish such as salmon, tuna, and cod.'),
    ('no_crustaceans', 'ALLERGENS.NO_CRUSTACEANS', 'Excludes crustaceans such as shrimp, crab, and lobster.'),
    ('no_mollusks', 'ALLERGENS.NO_MOLLUSKS', 'Excludes mollusks such as mussels, oysters, squid, and octopus.'),

    -- 5. Tohumlar
    ('no_sesame', 'ALLERGENS.NO_SESAME', 'Excludes sesame seeds and tahini.'),
    ('no_mustard_seed', 'ALLERGENS.NO_MUSTARD_SEED', 'Excludes mustard seeds.'),
    ('no_sunflower_seed', 'ALLERGENS.NO_SUNFLOWER_SEED', 'Excludes sunflower seeds.'),
    ('no_pumpkin_seed', 'ALLERGENS.NO_PUMPKIN_SEED', 'Excludes pumpkin seeds.'),
    ('no_poppy_seed', 'ALLERGENS.NO_POPPY_SEED', 'Excludes poppy seeds.'),
    ('no_flaxseed', 'ALLERGENS.NO_FLAXSEED', 'Excludes flaxseeds.'),

    -- 6. Meyveler
    ('no_strawberry', 'ALLERGENS.NO_STRAWBERRY', 'Excludes strawberries.'),
    ('no_kiwi', 'ALLERGENS.NO_KIWI', 'Excludes kiwi.'),
    ('no_peach', 'ALLERGENS.NO_PEACH', 'Excludes peaches and nectarines.'),
    ('no_apple', 'ALLERGENS.NO_APPLE', 'Excludes apples.'),
    ('no_banana', 'ALLERGENS.NO_BANANA', 'Excludes bananas.'),
    ('no_avocado', 'ALLERGENS.NO_AVOCADO', 'Excludes avocados.'),
    ('no_mango', 'ALLERGENS.NO_MANGO', 'Excludes mangoes.'),
    ('no_citrus', 'ALLERGENS.NO_CITRUS', 'Excludes citrus fruits such as orange, lemon, and grapefruit.'),
    ('no_cranberry', 'ALLERGENS.NO_CRANBERRY', 'Excludes cranberries.'),

    -- 7. Sebzeler, Baharatlar ve Katkı Maddeleri
    ('no_celery', 'ALLERGENS.NO_CELERY', 'Excludes celery.'),
    ('no_allium', 'ALLERGENS.NO_ALLIUM', 'Excludes garlic and onion family.'),
    ('no_sulfites', 'ALLERGENS.NO_SULFITES', 'Excludes sulfur dioxide and sulfite preservatives.'),
    ('no_turmeric', 'ALLERGENS.NO_TURMERIC', 'Excludes turmeric.'),
    ('no_pepper', 'ALLERGENS.NO_PEPPER', 'Excludes all peppers and peppercorn spices: black pepper, paprika, chili flakes, and fresh bell/hot peppers.'),

    -- 8. Özel Etiket Desteği
    ('other', 'ALLERGENS.OTHER', 'User-defined custom dietary restriction tag.')
ON CONFLICT (code) DO UPDATE SET
    i18n_key = EXCLUDED.i18n_key,
    description = EXCLUDED.description;