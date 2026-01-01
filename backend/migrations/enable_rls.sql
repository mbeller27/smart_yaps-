-- ================================================================
-- PostgreSQL Row-Level Security (RLS) Migration
-- Defense-in-Depth: Database-Level User Isolation
-- ================================================================
--
-- Purpose: Add an extra security layer that enforces user data
-- isolation at the database level, independent of application code.
--
-- IMPORTANT: This is OPTIONAL. Your application is already secure
-- with proper user_id filtering in all queries. RLS provides
-- redundancy in case of future bugs.
--
-- ================================================================

BEGIN;

-- Step 1: Enable Row-Level Security on sessions table
-- ================================================================
ALTER TABLE sessions ENABLE ROW LEVEL SECURITY;

-- Step 2: Create policy for user isolation
-- ================================================================
-- This policy ensures that:
-- - Users can only SELECT/INSERT/UPDATE/DELETE their own sessions
-- - Policy is enforced at the database level
-- - Works for ALL database operations

CREATE POLICY user_isolation_policy ON sessions
  FOR ALL  -- Applies to SELECT, INSERT, UPDATE, DELETE
  USING (user_id = current_setting('app.current_user_id', true));

-- Step 3: Allow unrestricted access for admin/service account (OPTIONAL)
-- ================================================================
-- If you have backend services that need to access all sessions
-- (e.g., analytics, admin panel), create a bypass policy:

-- CREATE POLICY admin_bypass_policy ON sessions
--   FOR ALL
--   TO admin_role  -- Create this role first
--   USING (true);

-- Step 4: Verify RLS is active
-- ================================================================
SELECT tablename, rowsecurity 
FROM pg_tables 
WHERE tablename = 'sessions';
-- Expected: rowsecurity = true

COMMIT;

-- ================================================================
-- APPLICATION CODE CHANGES (Required for RLS to work)
-- ================================================================
--
-- In backend/database.py, modify get_db():
--
-- async def get_db():
--     async with async_session_maker() as session:
--         # Extract user_id from current request context
--         user_id = get_current_user_id_from_context()
--         
--         if user_id:
--             # Set session variable for RLS
--             await session.execute(
--                 text(f"SET LOCAL app.current_user_id = '{user_id}'")
--             )
--         
--         yield session
--
-- ================================================================
-- TESTING RLS
-- ================================================================
--
-- Test 1: Set user context
-- SET app.current_user_id = 'user_abc123';
-- SELECT * FROM sessions;  -- Should only return sessions for user_abc123
--
-- Test 2: Change user context
-- SET app.current_user_id = 'user_def456';
-- SELECT * FROM sessions;  -- Should only return sessions for user_def456
--
-- Test 3: No user context (should return nothing)
-- RESET app.current_user_id;
-- SELECT * FROM sessions;  -- Should return 0 rows
--
-- ================================================================
-- ROLLBACK (If needed)
-- ================================================================
--
-- To disable RLS:
-- DROP POLICY user_isolation_policy ON sessions;
-- ALTER TABLE sessions DISABLE ROW LEVEL SECURITY;
--
-- ================================================================
