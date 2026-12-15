-- ============================================================================
-- PROJECT: SmartRecipeAssistant
-- FILE: 01_schema.sql
-- DESCRIPTION: Core PostgreSQL database schema supporting user profiles,
--              dietary restrictions, catalog recipes, saved AI adaptations,
--              and multimodal (CNN + LLM) chat sessions.
-- ============================================================================

-- Enable UUID generation for secure, non-guessable user and session IDs.
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ----------------------------------------------------------------------------
-- 1. USERS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(100) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    preferred_lang VARCHAR(5) DEFAULT 'tr' CHECK (preferred_lang IN ('en', 'tr')),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- ----------------------------------------------------------------------------
-- 2. DIETARY RESTRICTIONS (LOOKUP TABLE)
-- ----------------------------------------------------------------------------
CREATE TABLE dietary_restrictions (
    code VARCHAR(50) PRIMARY KEY,
    i18n_key VARCHAR(100) UNIQUE NOT NULL,
    description TEXT
);

-- ----------------------------------------------------------------------------
-- 3. USER RESTRICTIONS (MANY-TO-MANY JUNCTION TABLE)
-- ----------------------------------------------------------------------------
CREATE TABLE user_restrictions (
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    restriction_code VARCHAR(50) NOT NULL REFERENCES dietary_restrictions(code) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, restriction_code)
);

-- ----------------------------------------------------------------------------
-- 4. CATALOG RECIPES TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE recipes (
    id VARCHAR(64) PRIMARY KEY,
    title_key VARCHAR(100) NOT NULL,
    recipe_type VARCHAR(20) NOT NULL CHECK (recipe_type IN ('granny', 'classic', 'home_legends')),
    image_url TEXT NOT NULL,
    tag_keys TEXT[] NOT NULL DEFAULT '{}',
    conflicting_allergens TEXT[] DEFAULT '{}',
    base_recipe_json JSONB NOT NULL,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- ----------------------------------------------------------------------------
-- 5. USER SAVED RECIPES TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE user_saved_recipes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    source_recipe_id VARCHAR(64) REFERENCES recipes(id) ON DELETE SET NULL,
    title VARCHAR(255) NOT NULL,
    image_url TEXT NOT NULL,
    tag_keys TEXT[] NOT NULL DEFAULT '{}',
    adapted_recipe_json JSONB NOT NULL,
    applied_restrictions TEXT[] DEFAULT '{}',
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- ----------------------------------------------------------------------------
-- 6. CHAT SESSIONS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE chat_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL DEFAULT 'New Recipe Chat',
    target_recipe_id VARCHAR(64) REFERENCES recipes(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- ----------------------------------------------------------------------------
-- 7. CHAT MESSAGES TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE chat_messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    session_id UUID NOT NULL REFERENCES chat_sessions(id) ON DELETE CASCADE,
    sender VARCHAR(10) NOT NULL CHECK (sender IN ('user', 'ai')),
    message_text TEXT NOT NULL,
    image_url TEXT,
    hidden_context JSONB,
    cnn_metadata JSONB,
    adaptation_data JSONB,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- ----------------------------------------------------------------------------
-- 8. PERFORMANCE INDEXES
-- ----------------------------------------------------------------------------
CREATE INDEX idx_recipes_type ON recipes(recipe_type);
CREATE INDEX idx_saved_recipes_user ON user_saved_recipes(user_id);
CREATE INDEX idx_chat_sessions_user ON chat_sessions(user_id, updated_at DESC);
CREATE INDEX idx_chat_messages_session ON chat_messages(session_id, created_at ASC);