-- -----------------------------------------------------------------------------
-- RLS (Row Level Security) Management for bookings table
-- 
-- Use these queries to check, enable, or disable RLS on the bookings table
-- -----------------------------------------------------------------------------

-- =============================================================================
-- 1. CHECK CURRENT RLS STATUS
-- =============================================================================
-- Run this to see if RLS is currently enabled on the bookings table
SELECT 
    schemaname,
    tablename,
    rowsecurity as rls_enabled,
    CASE 
        WHEN rowsecurity THEN '✅ RLS is ENABLED'
        ELSE '❌ RLS is DISABLED'
    END as status
FROM pg_tables
WHERE schemaname = 'public' 
  AND tablename = 'bookings';

-- =============================================================================
-- 2. CHECK EXISTING RLS POLICIES
-- =============================================================================
-- Run this to see what RLS policies exist on the bookings table
SELECT 
    schemaname,
    tablename,
    policyname,
    permissive,
    roles,
    cmd as command_type,
    qual as using_expression,
    with_check as with_check_expression
FROM pg_policies
WHERE schemaname = 'public' 
  AND tablename = 'bookings';

-- =============================================================================
-- 3. ENABLE RLS ON bookings TABLE
-- =============================================================================
-- ⚠️ WARNING: Enabling RLS will block ALL access unless you have policies!
-- Make sure you have appropriate policies before enabling RLS.
-- 
-- To enable RLS, uncomment and run:
-- ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;

-- =============================================================================
-- 4. DISABLE RLS ON bookings TABLE
-- =============================================================================
-- ⚠️ WARNING: Disabling RLS removes security restrictions!
-- Only do this if you understand the security implications.
-- 
-- To disable RLS, uncomment and run:
-- ALTER TABLE public.bookings DISABLE ROW LEVEL SECURITY;

-- =============================================================================
-- 5. CREATE BASIC PUBLIC ACCESS POLICY (if RLS is enabled)
-- =============================================================================
-- If RLS is enabled and you want to allow public read/write access,
-- you can create a policy like this:
-- 
-- Uncomment to create a public access policy:
-- 
-- DROP POLICY IF EXISTS "Public Access" ON public.bookings;
-- CREATE POLICY "Public Access" 
-- ON public.bookings 
-- FOR ALL 
-- USING (true) 
-- WITH CHECK (true);
-- 
-- This policy allows anyone (authenticated or anonymous) to:
--   - SELECT (read) all rows
--   - INSERT (create) new rows
--   - UPDATE existing rows
--   - DELETE rows

-- =============================================================================
-- 6. REMOVE ALL POLICIES (if needed)
-- =============================================================================
-- To remove all policies from the bookings table:
-- 
-- DROP POLICY IF EXISTS "Public Access" ON public.bookings;
-- -- Add other policy names here if you have custom policies

-- =============================================================================
-- NOTES:
-- =============================================================================
-- 1. The cleanup function (cleanup_expired_reservations) uses SECURITY DEFINER,
--    which means it runs with postgres privileges and bypasses RLS.
--    So RLS status on bookings table does NOT affect the cleanup function.
--
-- 2. RLS affects client-side access (from storage.js, make-reservation.html, etc.)
--    If RLS is enabled without policies, client-side operations will fail.
--
-- 3. For a public reservation system, you typically want:
--    - RLS ENABLED with a "Public Access" policy (allows anyone to read/write)
--    OR
--    - RLS DISABLED (simpler, but less secure)
--
-- 4. Current recommendation:
--    - If you want security: Enable RLS + create a public access policy
--    - If you want simplicity: Keep RLS disabled (current default in Supabase)




