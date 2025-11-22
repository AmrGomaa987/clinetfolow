-- Migration: Add status, paid_date, and notes fields to invoices table
-- Run this SQL in your Supabase SQL editor

-- Add status column if it doesn't exist
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'invoices' 
        AND column_name = 'status'
    ) THEN
        ALTER TABLE invoices 
        ADD COLUMN status TEXT NOT NULL DEFAULT 'unpaid';
        
        -- Update existing invoices based on due date
        UPDATE invoices 
        SET status = CASE 
            WHEN due_date < NOW() THEN 'overdue'
            ELSE 'unpaid'
        END;
    END IF;
END $$;

-- Add paid_date column if it doesn't exist
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'invoices' 
        AND column_name = 'paid_date'
    ) THEN
        ALTER TABLE invoices 
        ADD COLUMN paid_date TIMESTAMPTZ;
    END IF;
END $$;

-- Add notes column if it doesn't exist
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'invoices' 
        AND column_name = 'notes'
    ) THEN
        ALTER TABLE invoices 
        ADD COLUMN notes TEXT;
    END IF;
END $$;

-- Add constraint for status values
DO $$ 
BEGIN
    ALTER TABLE invoices 
    ADD CONSTRAINT invoice_status_check CHECK (
        status IN ('paid', 'unpaid', 'overdue', 'cancelled')
    );
EXCEPTION
    WHEN duplicate_object THEN
        NULL;
END $$;

-- Add comment
COMMENT ON COLUMN invoices.status IS 'Invoice status: paid, unpaid, overdue, or cancelled';
COMMENT ON COLUMN invoices.paid_date IS 'Date when invoice was marked as paid';
COMMENT ON COLUMN invoices.notes IS 'Additional notes or comments for the invoice';

