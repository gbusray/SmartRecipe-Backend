-- ============================================================================
-- PROJECT: SmartRecipeAssistant
-- FILE: 04_add_chat_adaptation_data.sql
-- DESCRIPTION: Idempotent migration adding structured LLM adaptation payload
--              storage (JSONB) to chat_messages.
-- ============================================================================

ALTER TABLE chat_messages
ADD COLUMN IF NOT EXISTS adaptation_data JSONB;
