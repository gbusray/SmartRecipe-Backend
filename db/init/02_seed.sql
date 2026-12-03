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
        'legacy_sw_meatballs_001',
        'RECIPES.MEATBALLS',
        'granny',
        'https://images.unsplash.com/photo-1529042410759-befb1204b468?auto=format&fit=crop&q=80&w=800',
        ARRAY['RECIPES.TAGS.LEGACY', 'RECIPES.TAGS.CONTAINS_DAIRY', 'RECIPES.TAGS.CONTAINS_GLUTEN'],
        ARRAY['gluten_free', 'dairy_free'],
        '{
            "servings": 4,
            "prep_time_min": 35,
            "ingredients": [
                {"item": "Ground Beef", "amount": "500g", "allergen_flag": null},
                {"item": "Wheat Breadcrumbs", "amount": "1/2 cup", "allergen_flag": "gluten_free"},
                {"item": "Cow Milk (for gravy)", "amount": "1 cup", "allergen_flag": "dairy_free"},
                {"item": "Wheat Flour", "amount": "2 tbsp", "allergen_flag": "gluten_free"},
                {"item": "Grated Onion", "amount": "1 medium", "allergen_flag": null},
                {"item": "Egg", "amount": "1 large", "allergen_flag": null}
            ],
            "steps": [
                "Mix grated onion, ground beef, egg, and breadcrumbs in a bowl.",
                "Roll into small meatballs and sear in a pan until golden brown.",
                "Whisk flour and milk into pan drippings to create a traditional creamy gravy."
            ]
        }'::jsonb
    ),
    (
        'classic_burger_002',
        'RECIPES.BURGER',
        'classic',
        'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&fit=crop&q=80&w=800',
        ARRAY['RECIPES.TAGS.CLASSIC', 'RECIPES.TAGS.HIGH_PROTEIN'],
        ARRAY['gluten_free', 'no_tomato'],
        '{
            "servings": 2,
            "prep_time_min": 20,
            "ingredients": [
                {"item": "Beef Burger Patty", "amount": "300g", "allergen_flag": null},
                {"item": "Wheat Brioche Bun", "amount": "2 buns", "allergen_flag": "gluten_free"},
                {"item": "Cheddar Cheese Slice", "amount": "2 slices", "allergen_flag": null},
                {"item": "Sliced Tomato", "amount": "2 slices", "allergen_flag": "no_tomato"},
                {"item": "Lettuce", "amount": "2 leaves", "allergen_flag": null}
            ],
            "steps": [
                "Season beef patties with salt and black pepper and grill for 4 minutes per side.",
                "Top with cheddar cheese during the last minute to melt.",
                "Assemble inside toasted buns with lettuce and tomato."
            ]
        }'::jsonb
    ),
    (
        'legacy_trilece_003',
        'RECIPES.TRILECE',
        'granny',
        'https://images.unsplash.com/photo-1578985545062-69928b1d9587?auto=format&fit=crop&q=80&w=800',
        ARRAY['RECIPES.TAGS.LEGACY', 'RECIPES.TAGS.CONTAINS_DAIRY', 'RECIPES.TAGS.CONTAINS_GLUTEN'],
        ARRAY['gluten_free', 'dairy_free'],
        '{
            "servings": 6,
            "prep_time_min": 45,
            "ingredients": [
                {"item": "Cow Milk", "amount": "1 Liter", "i18n_key": "RECIPES.INGREDIENTS.MILK", "allergen_flag": "dairy_free"},
                {"item": "Wheat Flour", "amount": "2 Cups", "i18n_key": "RECIPES.INGREDIENTS.FLOUR", "allergen_flag": "gluten_free"},
                {"item": "White Sugar", "amount": "1 Cup", "i18n_key": "RECIPES.INGREDIENTS.SUGAR", "allergen_flag": null},
                {"item": "Eggs", "amount": "5 large", "allergen_flag": null}
            ],
            "steps": [
                "Whisk eggs and sugar until fluffy, then gently fold in wheat flour.",
                "Bake sponge cake at 170C for 30 minutes and poke holes once cooled.",
                "Pour traditional milk mixture over the sponge and chill."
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