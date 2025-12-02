-- Add temperature and purpose columns to bookings table
-- This script adds these columns if they don't already exist
-- 
-- How to use:
--   1. Open Supabase Dashboard → SQL Editor
--   2. Paste this entire script and run it
--   3. The script will safely add the columns only if they don't exist

-- Add temperature column (for water bath reservations)
DO $$
BEGIN
    -- Check if the temperature column already exists
    IF NOT EXISTS (
        SELECT 1 
        FROM information_schema.columns 
        WHERE table_schema = 'public' 
        AND table_name = 'bookings' 
        AND column_name = 'temperature'
    ) THEN
        -- Add the temperature column as text (to store values like "50°C")
        ALTER TABLE public.bookings 
        ADD COLUMN temperature text;
        
        RAISE NOTICE '✅ Temperature column added successfully to bookings table';
    ELSE
        RAISE NOTICE 'ℹ️ Temperature column already exists in bookings table';
    END IF;
END $$;

-- Add purpose column (optional field for reservation purpose/notes)
DO $$
BEGIN
    -- Check if the purpose column already exists
    IF NOT EXISTS (
        SELECT 1 
        FROM information_schema.columns 
        WHERE table_schema = 'public' 
        AND table_name = 'bookings' 
        AND column_name = 'purpose'
    ) THEN
        -- Add the purpose column as text
        ALTER TABLE public.bookings 
        ADD COLUMN purpose text;
        
        RAISE NOTICE '✅ Purpose column added successfully to bookings table';
    ELSE
        RAISE NOTICE 'ℹ️ Purpose column already exists in bookings table';
    END IF;
END $$;

-- Verify the columns were added
SELECT 
    column_name,
    data_type,
    is_nullable,
    column_default
FROM information_schema.columns
WHERE table_schema = 'public' 
  AND table_name = 'bookings'
  AND column_name IN ('temperature', 'purpose')
ORDER BY column_name;

-- Add comments to document the columns
COMMENT ON COLUMN public.bookings.temperature IS 'Temperature setting for water bath instruments (e.g., "50°C"). Only used for Chem-Grade Water Bath and Food-Grade Water Bath reservations.';
COMMENT ON COLUMN public.bookings.purpose IS 'Optional purpose or notes for the reservation (e.g., "Sample preparation", "Quality testing").';

-- Display success message
DO $$
BEGIN
    RAISE NOTICE '';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Column addition complete!';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'The bookings table now includes:';
    RAISE NOTICE '  - temperature: For water bath temperature settings';
    RAISE NOTICE '  - purpose: For optional reservation notes';
    RAISE NOTICE '';
    RAISE NOTICE 'Existing reservations will have NULL values for these fields.';
    RAISE NOTICE 'New water bath reservations will include temperature data.';
    RAISE NOTICE '========================================';
END $$;
