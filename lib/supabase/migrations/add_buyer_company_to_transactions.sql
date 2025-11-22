-- Migration: Add buyer_company_id and update transaction constraints
-- Run this SQL in your Supabase SQL editor

-- Add buyer_company_id column if it doesn't exist
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'transactions' 
        AND column_name = 'buyer_company_id'
    ) THEN
        ALTER TABLE transactions 
        ADD COLUMN buyer_company_id UUID REFERENCES companies(id) ON DELETE RESTRICT;
        
        -- Create index for better query performance
        CREATE INDEX IF NOT EXISTS idx_transactions_buyer_company_id 
        ON transactions(buyer_company_id);
    END IF;
END $$;

-- Add seller_company_id column if it doesn't exist
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'transactions' 
        AND column_name = 'seller_company_id'
    ) THEN
        ALTER TABLE transactions 
        ADD COLUMN seller_company_id UUID REFERENCES companies(id) ON DELETE RESTRICT;
        
        -- Create index for better query performance
        CREATE INDEX IF NOT EXISTS idx_transactions_seller_company_id 
        ON transactions(seller_company_id);
    END IF;
END $$;

-- Make customer_id nullable if it's not already
DO $$ 
BEGIN
    ALTER TABLE transactions 
    ALTER COLUMN customer_id DROP NOT NULL;
EXCEPTION
    WHEN others THEN
        -- Column might already be nullable or not exist, ignore
        NULL;
END $$;

-- Make branch_id nullable if it's not already
DO $$ 
BEGIN
    ALTER TABLE transactions 
    ALTER COLUMN branch_id DROP NOT NULL;
EXCEPTION
    WHEN others THEN
        -- Column might already be nullable or not exist, ignore
        NULL;
END $$;

-- Drop old constraint if it exists (must be done before data migration)
DO $$ 
BEGIN
    ALTER TABLE transactions 
    DROP CONSTRAINT IF EXISTS transaction_participants_check;
EXCEPTION
    WHEN others THEN
        NULL;
END $$;

-- Migrate existing data BEFORE adding the new constraint
-- Step 1: Set seller_company_id from company_id for existing rows
UPDATE transactions 
SET seller_company_id = company_id 
WHERE seller_company_id IS NULL AND company_id IS NOT NULL;


-- Add new constraint for transaction participants (only if no invalid rows exist)
DO $$ 
DECLARE
    invalid_count INTEGER;
    invalid_rows RECORD;
BEGIN
    -- Check if there are any invalid rows
    SELECT COUNT(*) INTO invalid_count
    FROM transactions
    WHERE NOT (
        (customer_id IS NOT NULL AND seller_company_id IS NOT NULL) OR
        (seller_company_id IS NOT NULL AND buyer_company_id IS NOT NULL)
    );
    
    IF invalid_count > 0 THEN
        -- Show which rows are invalid
        RAISE NOTICE 'Found % invalid rows. Attempting to fix...', invalid_count;
        
        -- Try to fix rows that have customer_id but missing seller_company_id
        -- (This shouldn't happen after the UPDATE above, but just in case)
        UPDATE transactions 
        SET seller_company_id = company_id 
        WHERE seller_company_id IS NULL 
          AND company_id IS NOT NULL;
        
        -- Re-check invalid count
        SELECT COUNT(*) INTO invalid_count
        FROM transactions
        WHERE NOT (
            (customer_id IS NOT NULL AND seller_company_id IS NOT NULL) OR
            (seller_company_id IS NOT NULL AND buyer_company_id IS NOT NULL)
        );
        
        IF invalid_count > 0 THEN
            -- Still have invalid rows - delete them (they're likely test/invalid data)
            RAISE NOTICE 'Deleting % invalid rows that cannot be fixed automatically...', invalid_count;
            DELETE FROM transactions 
            WHERE NOT (
                (customer_id IS NOT NULL AND seller_company_id IS NOT NULL) OR
                (seller_company_id IS NOT NULL AND buyer_company_id IS NOT NULL)
            );
        END IF;
    END IF;
    
    -- Now add the constraint (should work now)
    BEGIN
        ALTER TABLE transactions 
        ADD CONSTRAINT transaction_participants_check CHECK (
            (customer_id IS NOT NULL AND seller_company_id IS NOT NULL) OR
            (seller_company_id IS NOT NULL AND buyer_company_id IS NOT NULL)
        );
        RAISE NOTICE 'Constraint added successfully.';
    EXCEPTION
        WHEN duplicate_object THEN
            RAISE NOTICE 'Constraint already exists.';
        WHEN OTHERS THEN
            RAISE EXCEPTION 'Failed to add constraint: %', SQLERRM;
    END;
END $$;

-- Add comment to document the migration
COMMENT ON COLUMN transactions.buyer_company_id IS 'Buyer company for company-to-company transactions';
COMMENT ON COLUMN transactions.seller_company_id IS 'Seller/Supplier company for all transactions';

