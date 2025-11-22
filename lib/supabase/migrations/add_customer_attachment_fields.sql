-- Migration: Add missing fields to customer_attachments table
-- Run this SQL in your Supabase SQL editor

-- Add storage_path column if it doesn't exist
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'customer_attachments' 
        AND column_name = 'storage_path'
    ) THEN
        ALTER TABLE customer_attachments 
        ADD COLUMN storage_path TEXT;
    END IF;
END $$;

-- Add mime_type column if it doesn't exist
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'customer_attachments' 
        AND column_name = 'mime_type'
    ) THEN
        ALTER TABLE customer_attachments 
        ADD COLUMN mime_type TEXT;
    END IF;
END $$;

-- Add uploaded_by column if it doesn't exist
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'customer_attachments' 
        AND column_name = 'uploaded_by'
    ) THEN
        ALTER TABLE customer_attachments 
        ADD COLUMN uploaded_by TEXT;
    END IF;
END $$;

-- Add comments
COMMENT ON COLUMN customer_attachments.storage_path IS 'Path to file in storage bucket';
COMMENT ON COLUMN customer_attachments.mime_type IS 'MIME type of the file (e.g., image/jpeg, application/pdf)';
COMMENT ON COLUMN customer_attachments.uploaded_by IS 'User ID who uploaded the file';

