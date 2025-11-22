# Database Migration Required

## Issue
The transaction save is failing because the `buyer_company_id` column doesn't exist in your `transactions` table.

## Solution
Run the migration script to add the missing column.

### Steps:

1. **Open Supabase Dashboard**
   - Go to your Supabase project dashboard
   - Navigate to the SQL Editor

2. **Run the Migration Script**
   - Copy the contents of `lib/supabase/migrations/add_buyer_company_to_transactions.sql`
   - Paste it into the SQL Editor
   - Click "Run" to execute the migration

3. **Verify the Migration**
   - The script will:
     - Add `buyer_company_id` column if it doesn't exist
     - Add `seller_company_id` column if it doesn't exist
     - Make `customer_id` and `branch_id` nullable
     - Update the constraint to support both transaction types
     - Create necessary indexes
     - Migrate existing data

### Alternative: Quick Fix (Temporary)
If you can't run the migration immediately, the code will now show a clear error message directing you to run the migration. However, company-to-company transactions won't work until the migration is complete.

### After Migration
Once the migration is complete, all transaction types will work:
- ✅ Customer to Supplier Company
- ✅ Buyer Company to Supplier Company

