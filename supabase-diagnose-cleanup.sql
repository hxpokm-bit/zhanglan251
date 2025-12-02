-- -----------------------------------------------------------------------------
-- Bookings RLS & Cleanup Health Checks
-- 
-- Comprehensive diagnostic queries to check:
--   - bookings table structure and RLS status
--   - RLS policies configuration
--   - cleanup function existence and permissions
--   - pg_cron job scheduling
--   - cleanup execution history and logs
--   - expired reservations detection
-- 
-- Run these queries in Supabase SQL Editor to verify system health
-- -----------------------------------------------------------------------------

-- 1. Check if bookings table exists and its structure
SELECT 
    table_name,
    column_name,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_schema = 'public' 
  AND table_name = 'bookings'
ORDER BY ordinal_position;

-- 2. Check if RLS is enabled on bookings table
SELECT 
    schemaname,
    tablename,
    rowsecurity as rls_enabled
FROM pg_tables
WHERE schemaname = 'public' 
  AND tablename = 'bookings';

-- 3. Check RLS policies on bookings table
SELECT 
    schemaname,
    tablename,
    policyname,
    permissive,
    roles,
    cmd,
    qual,
    with_check
FROM pg_policies
WHERE schemaname = 'public' 
  AND tablename = 'bookings';

-- 4. Check if cleanup function exists and its properties
SELECT 
    p.proname as function_name,
    pg_get_userbyid(p.proowner) as owner,
    p.prosecdef as security_definer,
    p.proconfig as settings
FROM pg_proc p
JOIN pg_namespace n ON p.pronamespace = n.oid
WHERE n.nspname = 'public' 
  AND p.proname = 'cleanup_expired_reservations';

-- 5. Test direct access to bookings table (should work if you're postgres/service_role)
SELECT COUNT(*) as total_reservations FROM public.bookings;

-- 6. Test if we can read expired reservations
-- NOTE: Using correct column names: user_name, start_time, end_time (not names, startTime, endTime)
SELECT 
    user_name,
    instrument,
    date,
    start_time,
    end_time,
    timezone(
        'America/Chicago',
        (date || ' ' || end_time)::timestamp without time zone
    ) as end_time_central,
    timezone('America/Chicago', now()) as current_central_time
FROM public.bookings
WHERE 
    date is not null 
    AND end_time is not null
    AND end_time <> ''
    AND (
        timezone(
            'America/Chicago',
            (date || ' ' || end_time)::timestamp without time zone
        )
    ) < timezone('America/Chicago', now())
LIMIT 10;

-- 7. Check pg_cron jobs
SELECT 
    jobid,
    jobname,
    schedule,
    command,
    nodename,
    nodeport,
    database,
    username,
    active
FROM cron.job
WHERE jobname = 'cleanup-expired-reservations';

-- 8. Check recent cleanup log entries
SELECT 
    id,
    deleted_count,
    ran_at,
    instrument_names,
    reservation_names
FROM public.reservation_cleanup_log
ORDER BY ran_at DESC
LIMIT 10;

-- 9. Check cleanup details (if any)
SELECT 
    d.id,
    d.cleanup_log_id,
    d.reservation_name,
    d.instrument_name,
    d.reservation_date,
    d.start_time,
    d.end_time,
    d.deleted_at,
    l.ran_at
FROM public.reservation_cleanup_details d
JOIN public.reservation_cleanup_log l ON d.cleanup_log_id = l.id
ORDER BY d.deleted_at DESC
LIMIT 20;

-- 10. Count total expired reservations (should match what cleanup would delete)
SELECT 
    COUNT(*) as expired_count,
    COUNT(DISTINCT instrument) as affected_instruments,
    COUNT(DISTINCT user_name) as affected_users
FROM public.bookings
WHERE 
    date is not null 
    AND end_time is not null
    AND end_time <> ''
    AND (
        timezone(
            'America/Chicago',
            (date || ' ' || end_time)::timestamp without time zone
        )
    ) < timezone('America/Chicago', now());
