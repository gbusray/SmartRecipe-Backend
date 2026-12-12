-- ============================================================================
-- PROJECT: SmartRecipeAssistant
-- FILE: 08_scope_custom_restrictions_per_user.sql
-- DESCRIPTION: Adds per-user ownership (created_by_user_id) to dietary_restrictions
--              so user-defined custom_... tags are strictly visible only to their owner,
--              and removes orphaned test custom tags such as custom_no_lettuce.
-- ============================================================================

ALTER TABLE dietary_restrictions
ADD COLUMN IF NOT EXISTS created_by_user_id UUID REFERENCES users(id) ON DELETE CASCADE;

CREATE INDEX IF NOT EXISTS idx_dietary_restrictions_owner
    ON dietary_restrictions(created_by_user_id);

-- Remove explicitly unwanted test tag
DELETE FROM dietary_restrictions WHERE code = 'custom_no_lettuce';

-- Backfill ownership for any existing custom_... tags actively used by a user
UPDATE dietary_restrictions d
SET created_by_user_id = ur.user_id
FROM user_restrictions ur
WHERE d.code = ur.restriction_code
  AND d.code LIKE 'custom_%'
  AND d.created_by_user_id IS NULL;

-- Remove unowned orphan custom_... tags not linked to any user
DELETE FROM dietary_restrictions
WHERE code LIKE 'custom_%'
  AND created_by_user_id IS NULL;
