-- Migration: Make manager_id nullable in companies table
-- This allows deleting users who are managers without breaking foreign key constraints

-- Make manager_id nullable
ALTER TABLE companies 
ALTER COLUMN manager_id DROP NOT NULL;

-- Add comment
COMMENT ON COLUMN companies.manager_id IS 'Manager/representative of the company. Can be NULL if unassigned.';

