-- ============================================================================
-- PROJECT: SmartRecipeAssistant
-- FILE: 02_seed.sql
-- DESCRIPTION: Idempotent seed data matching Angular i18n keys (en.json/tr.json)
--              and dashboard.ts mock state.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. SEED DIETARY RESTRICTIONS
-- Matches the exact keys in public/i18n/en.json & tr.json.
-- ----------------------------------------------------------------------------
INSERT INTO dietary_restrictions (code, i18n_key, description)
VALUES
    ('gluten_free', 'ALLERGENS.GLUTEN_FREE', 'Excludes wheat, barley, rye, and standard flour.'),
    ('dairy_free', 'ALLERGENS.DAIRY_FREE', 'Excludes cow milk, yogurt, and goat milk.'),
    ('no_tomato', 'ALLERGENS.NO_TOMATO', 'Excludes fresh tomatoes, tomato paste, and tomato sauces.'),
    ('no_mint', 'ALLERGENS.NO_MINT', 'Strictly excludes fresh or dried mint leaves and mint flavoring.')
ON CONFLICT (code) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 2. SEED DEFAULT DEVELOPER USER
-- Matches AuthService default user in auth.service.ts.
-- Note: Password hash below represents 'SmartRecipe2026!' (bcrypt placeholder).
-- ----------------------------------------------------------------------------
INSERT INTO users (id, name, email, password_hash, preferred_lang)
VALUES (
    '11111111-1111-1111-1111-111111111111',
    'Gevher Büşra',
    'gevherbusra@smartrecipe.app',
    '$2b$12$KIX/x8p2vL9zQ1wR5tY8uO.7kM3nJ6pL2wQ9xR4vT1yU8iO0pA2eC',
    'tr'
)
ON CONFLICT (email) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 3. SEED ACTIVE USER RESTRICTIONS
-- Links the default user to their active dietary restrictions.
-- ----------------------------------------------------------------------------
INSERT INTO user_restrictions (user_id, restriction_code)
VALUES
    ('11111111-1111-1111-1111-111111111111', 'gluten_free'),
    ('11111111-1111-1111-1111-111111111111', 'dairy_free'),
    ('11111111-1111-1111-1111-111111111111', 'no_tomato'),
    ('11111111-1111-1111-1111-111111111111', 'no_mint')
ON CONFLICT (user_id, restriction_code) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 4. SEED CATALOG RECIPES ('granny' & 'classic')
-- Matches dashboard.ts grannysRecipes signal & en.json/tr.json keys.
-- ----------------------------------------------------------------------------
INSERT INTO recipes (id, title_key, recipe_type, image_url, tag_keys, conflicting_allergens, base_recipe_json)
VALUES
    (
        'classic_burger_002',
        'RECIPES.BURGER',
        'classic',
        'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&fit=crop&q=80&w=800',
        ARRAY['RECIPES.TAGS.CLASSIC', 'RECIPES.TAGS.HIGH_PROTEIN'],
        ARRAY['no_red_meat', 'no_tomato'],
        '{
            "servings": 2,
            "prep_time_min": 25,
            "ingredients": [
                {"item": "Dana Döş Kıyma", "amount": "500 g", "allergen_flag": "no_red_meat"},
                {"item": "Ketçap", "amount": "1 yemek kaşığı (15 ml)", "allergen_flag": "no_tomato"},
                {"item": "Tuz", "amount": "1 çay kaşığı (5 g)", "allergen_flag": null},
                {"item": "Karabiber", "amount": "1/2 çay kaşığı", "allergen_flag": null}
            ],
            "steps": [
                "500 g dana döş kıymayı ketçap, tuz ve karabiberle nazikçe harmanlayıp köfte başı ~200 g kalın köfteler hazırlayın.",
                "Kızgın tavada iki yüzünü mühürleyip kalın olduğu için fırında içini pişirin."
            ]
        }'::jsonb
    )
ON CONFLICT (id) DO UPDATE SET
    base_recipe_json = EXCLUDED.base_recipe_json,
    conflicting_allergens = EXCLUDED.conflicting_allergens;

-- ----------------------------------------------------------------------------
-- 5. SEED USER SAVED RECIPES ('saved' vault)
-- Matches dashboard.ts savedRecipes signal (Matcha Latte & GF Pancakes).
-- ----------------------------------------------------------------------------
INSERT INTO user_saved_recipes (id, user_id, source_recipe_id, title, image_url, tag_keys, adapted_recipe_json, applied_restrictions)
VALUES
    (
        '22222222-2222-2222-2222-222222222201',
        '11111111-1111-1111-1111-111111111111',
        NULL,
        'RECIPES.MATCHA',
        'https://images.unsplash.com/photo-1536514072410-5019a3c69182?auto=format&fit=crop&q=80&w=800',
        ARRAY['ALLERGENS.DAIRY_FREE', 'RECIPES.TAGS.BEVERAGE'],
        '{
            "servings": 1,
            "prep_time_min": 5,
            "ingredients": [
                {"item": "Ceremonial Grade Matcha Powder", "amount": "1.5 tsp"},
                {"item": "Warm Water (80C)", "amount": "60 ml"},
                {"item": "Unsweetened Almond Milk", "amount": "180 ml"}
            ],
            "steps": [
                "Sift ceremonial matcha into a chawan (tea bowl).",
                "Add 80C water and whisk briskly in a W-motion using a bamboo chasen until frothy.",
                "Pour over steamed or iced almond milk."
            ]
        }'::jsonb,
        ARRAY['dairy_free', 'gluten_free']
    ),
    (
        '22222222-2222-2222-2222-222222222202',
        '11111111-1111-1111-1111-111111111111',
        NULL,
        'RECIPES.PANCAKES',
        'https://images.unsplash.com/photo-1528207776546-384cb1119671?auto=format&fit=crop&q=80&w=800',
        ARRAY['ALLERGENS.GLUTEN_FREE', 'RECIPES.TAGS.BREAKFAST'],
        '{
            "servings": 1,
            "prep_time_min": 15,
            "ingredients": [
                {"item": "Eggs", "amount": "3 large"},
                {"item": "Plant-Based Milk", "amount": "3/4 cup"},
                {"item": "Gluten-Free Flour", "amount": "4.5 tbsp"},
                {"item": "White Sugar", "amount": "1 tbsp"},
                {"item": "Vanilla Extract", "amount": "1.5 tsp"}
            ],
            "steps": [
                "Whisk eggs, sugar, vanilla extract, and plant-based milk until smooth.",
                "Gradually whisk in gluten-free flour until batter is lump-free.",
                "Cook thin crepes/pancakes on a lightly oiled non-stick pan for 1-2 minutes per side."
            ]
        }'::jsonb,
        ARRAY['gluten_free', 'dairy_free']
    )
ON CONFLICT (id) DO NOTHING;