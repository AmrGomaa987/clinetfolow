-- Script to identify and fix invalid transactions before running the main migration
-- Run this FIRST if you get a constraint violation error

-- Step 1: See which rows are invalid
SELECT 
    id,
    customer_id,
    company_id,
    seller_company_id,
    buyer_company_id,
    transaction_date,
    total_amount,
    CASE 
        WHEN customer_id IS NOT NULL AND seller_company_id IS NOT NULL THEN 'Valid: Customer to Company'
        WHEN seller_company_id IS NOT NULL AND buyer_company_id IS NOT NULL THEN 'Valid: Company to Company'
        WHEN customer_id IS NOT NULL AND company_id IS NOT NULL AND seller_company_id IS NULL THEN 'Fix: Set seller_company_id = company_id'
        WHEN customer_id IS NULL AND company_id IS NOT NULL AND seller_company_id IS NULL THEN 'Fix: Set seller_company_id = company_id'
        ELSE 'Invalid: Needs manual review'
    END AS status
FROM transactions
WHERE NOT (
    (customer_id IS NOT NULL AND seller_company_id IS NOT NULL) OR
    (seller_company_id IS NOT NULL AND buyer_company_id IS NOT NULL)
)
ORDER BY transaction_date DESC;

-- Step 2: Fix rows that have company_id but missing seller_company_id
UPDATE transactions 
SET seller_company_id = company_id 
WHERE seller_company_id IS NULL 
  AND company_id IS NOT NULL;

-- Step 3: After fixing, verify all rows are valid
SELECT 
    COUNT(*) as total_rows,
    COUNT(CASE WHEN (customer_id IS NOT NULL AND seller_company_id IS NOT NULL) THEN 1 END) as valid_customer_txns,
    COUNT(CASE WHEN (seller_company_id IS NOT NULL AND buyer_company_id IS NOT NULL) THEN 1 END) as valid_company_txns,
    COUNT(CASE WHEN NOT (
        (customer_id IS NOT NULL AND seller_company_id IS NOT NULL) OR
        (seller_company_id IS NOT NULL AND buyer_company_id IS NOT NULL)
    ) THEN 1 END) as invalid_rows
FROM transactions;

-- Step 4: If there are still invalid rows, you may need to:
-- Option A: Delete them (if they're test data)
-- DELETE FROM transactions 
-- WHERE NOT (
--     (customer_id IS NOT NULL AND seller_company_id IS NOT NULL) OR
--     (seller_company_id IS NOT NULL AND buyer_company_id IS NOT NULL)
-- );

-- Option B: Manually fix them by setting appropriate values
-- UPDATE transactions 
-- SET seller_company_id = '<some-company-id>'
-- WHERE id = '<transaction-id>';

