-- ============================================
-- FINDING GAPS IN SEQUENCES
-- ============================================

-- Database: practice_database.db
-- Purpose: Demonstrate various methods to find gaps in sequences

-- Common problem: Finding missing numbers in a sequence (e.g., order IDs, invoice numbers)

-- ============================================
-- 1. Simple Gap Detection Using ROW_NUMBER()
-- ============================================

-- Find gaps in order_id sequence
WITH numbered_orders AS (
    SELECT 
        order_id,
        ROW_NUMBER() OVER (ORDER BY order_id) AS expected_id
    FROM orders
)
SELECT 
    expected_id AS gap_start,
    order_id - 1 AS gap_end,
    order_id - expected_id AS gap_size
FROM numbered_orders
WHERE order_id != expected_id;

-- ============================================
-- 2. Finding Gaps Using LAG()
-- ============================================

-- Find gaps between consecutive order_ids
WITH order_gaps AS (
    SELECT 
        order_id,
        LAG(order_id) OVER (ORDER BY order_id) AS prev_order_id
    FROM orders
)
SELECT 
    prev_order_id + 1 AS gap_start,
    order_id - 1 AS gap_end,
    order_id - prev_order_id - 1 AS gap_size
FROM order_gaps
WHERE order_id - prev_order_id > 1
ORDER BY gap_start;

-- ============================================
-- 3. Finding Gaps Using NOT EXISTS
-- ============================================

-- Find missing order_ids in a range
-- Assumes you know the expected range (e.g., 1 to MAX(order_id))
SELECT 
    missing_id
FROM (
    SELECT 
        (SELECT MAX(order_id) FROM orders) AS max_id
) max_val
CROSS JOIN (
    -- Generate sequence (SQLite doesn't have number table, so we use recursive CTE)
    WITH RECURSIVE numbers(n) AS (
        SELECT 1
        UNION ALL
        SELECT n + 1 FROM numbers
        WHERE n < (SELECT MAX(order_id) FROM orders)
    )
    SELECT n AS missing_id FROM numbers
) seq
WHERE NOT EXISTS (
    SELECT 1 FROM orders o WHERE o.order_id = seq.missing_id
)
ORDER BY missing_id;

-- ============================================
-- 4. Recursive CTE for Gap Detection
-- ============================================

-- Find all gaps in sequence
WITH RECURSIVE sequence_range AS (
    -- Start with minimum value
    SELECT MIN(order_id) AS current_id, MAX(order_id) AS max_id
    FROM orders
    
    UNION ALL
    
    -- Recursively increment
    SELECT current_id + 1, max_id
    FROM sequence_range
    WHERE current_id < max_id
)
SELECT 
    sr.current_id AS missing_id
FROM sequence_range sr
WHERE NOT EXISTS (
    SELECT 1 FROM orders o WHERE o.order_id = sr.current_id
)
ORDER BY sr.current_id;

-- ============================================
-- 5. Finding Gaps in Date Sequences
-- ============================================

-- Find missing dates in order sequence
WITH date_range AS (
    SELECT 
        date(MIN(order_date)) AS start_date,
        date(MAX(order_date)) AS end_date
    FROM orders
),
date_sequence AS (
    SELECT start_date AS order_date
    FROM date_range
    
    UNION ALL
    
    SELECT date(order_date, '+1 day')
    FROM date_sequence, date_range
    WHERE date(order_date, '+1 day') <= end_date
)
SELECT 
    ds.order_date AS missing_date
FROM date_sequence ds
WHERE NOT EXISTS (
    SELECT 1 
    FROM orders o 
    WHERE date(o.order_date) = ds.order_date
)
ORDER BY ds.order_date;

-- ============================================
-- 6. Finding Gaps by Group (e.g., per customer)
-- ============================================

-- Find gaps in order sequence per customer
WITH customer_order_gaps AS (
    SELECT 
        customer_id,
        order_id,
        LAG(order_id) OVER (PARTITION BY customer_id ORDER BY order_id) AS prev_order_id
    FROM orders
    WHERE customer_id IS NOT NULL
)
SELECT 
    customer_id,
    prev_order_id + 1 AS gap_start,
    order_id - 1 AS gap_end
FROM customer_order_gaps
WHERE order_id - prev_order_id > 1
ORDER BY customer_id, gap_start;

-- ============================================
-- 7. Finding Consecutive Gaps
-- ============================================

-- Find ranges of consecutive missing IDs
WITH gaps AS (
    SELECT 
        order_id,
        LAG(order_id) OVER (ORDER BY order_id) AS prev_order_id,
        order_id - LAG(order_id) OVER (ORDER BY order_id) AS gap_size
    FROM orders
),
gap_ranges AS (
    SELECT 
        prev_order_id + 1 AS gap_start,
        order_id - 1 AS gap_end,
        gap_size - 1 AS consecutive_missing
    FROM gaps
    WHERE gap_size > 1
)
SELECT 
    gap_start,
    gap_end,
    consecutive_missing,
    CASE 
        WHEN gap_start = gap_end THEN CAST(gap_start AS TEXT)
        ELSE gap_start || ' to ' || gap_end
    END AS gap_description
FROM gap_ranges
ORDER BY gap_start;

-- ============================================
-- 8. Finding Next Available ID
-- ============================================

-- Find the next available order_id
SELECT 
    COALESCE(MAX(order_id), 0) + 1 AS next_available_id
FROM orders;

-- Or find the first gap (smallest missing ID)
WITH numbered_orders AS (
    SELECT 
        order_id,
        ROW_NUMBER() OVER (ORDER BY order_id) AS expected_id
    FROM orders
)
SELECT 
    MIN(expected_id) AS first_available_id
FROM numbered_orders
WHERE order_id != expected_id;

-- If no gaps, return max + 1
SELECT 
    CASE 
        WHEN MIN(expected_id) IS NOT NULL THEN MIN(expected_id)
        ELSE (SELECT MAX(order_id) FROM orders) + 1
    END AS next_available_id
FROM (
    SELECT 
        order_id,
        ROW_NUMBER() OVER (ORDER BY order_id) AS expected_id
    FROM orders
) numbered
WHERE order_id != expected_id;

-- ============================================
-- 9. Finding Gaps Using Window Functions
-- ============================================

-- Comprehensive gap analysis
SELECT 
    prev_id + 1 AS gap_start,
    current_id - 1 AS gap_end,
    current_id - prev_id - 1 AS gap_size,
    CASE 
        WHEN current_id - prev_id - 1 = 1 THEN 'Single gap'
        ELSE 'Multiple gaps'
    END AS gap_type
FROM (
    SELECT 
        order_id AS current_id,
        LAG(order_id) OVER (ORDER BY order_id) AS prev_id
    FROM orders
) gap_analysis
WHERE current_id - prev_id > 1
ORDER BY gap_start;

-- ============================================
-- 10. Finding Gaps in Specific Range
-- ============================================

-- Find gaps between specific values (e.g., 100 to 200)
WITH RECURSIVE number_sequence(n) AS (
    SELECT 100
    UNION ALL
    SELECT n + 1 FROM number_sequence
    WHERE n < 200
)
SELECT 
    n AS missing_id
FROM number_sequence
WHERE NOT EXISTS (
    SELECT 1 FROM orders WHERE order_id = n
)
ORDER BY n;

-- ============================================
-- 11. Gap Statistics
-- ============================================

-- Get statistics about gaps
WITH gaps AS (
    SELECT 
        order_id,
        LAG(order_id) OVER (ORDER BY order_id) AS prev_order_id
    FROM orders
),
gap_info AS (
    SELECT 
        prev_order_id + 1 AS gap_start,
        order_id - 1 AS gap_end,
        order_id - prev_order_id - 1 AS gap_size
    FROM gaps
    WHERE order_id - prev_order_id > 1
)
SELECT 
    COUNT(*) AS total_gaps,
    SUM(gap_size) AS total_missing_ids,
    AVG(gap_size) AS avg_gap_size,
    MIN(gap_size) AS min_gap_size,
    MAX(gap_size) AS max_gap_size,
    MIN(gap_start) AS first_gap,
    MAX(gap_end) AS last_gap
FROM gap_info;

-- ============================================
-- 12. Practical Example: Invoice Number Gaps
-- ============================================

-- Assuming you have an invoice_numbers table or sequence
-- Find missing invoice numbers
WITH invoice_gaps AS (
    SELECT 
        invoice_number,
        LAG(invoice_number) OVER (ORDER BY invoice_number) AS prev_invoice
    FROM invoices  -- Assuming this table exists
)
SELECT 
    prev_invoice + 1 AS missing_invoice_start,
    invoice_number - 1 AS missing_invoice_end,
    invoice_number - prev_invoice - 1 AS count_missing
FROM invoice_gaps
WHERE invoice_number - prev_invoice > 1
ORDER BY missing_invoice_start;

-- ============================================
-- 13. Finding Gaps with Date Ranges
-- ============================================

-- Find date ranges with no orders
WITH order_dates AS (
    SELECT DISTINCT date(order_date) AS order_date
    FROM orders
),
date_gaps AS (
    SELECT 
        order_date,
        LAG(order_date) OVER (ORDER BY order_date) AS prev_date,
        julianday(order_date) - julianday(LAG(order_date) OVER (ORDER BY order_date)) AS days_diff
    FROM order_dates
)
SELECT 
    date(prev_date, '+1 day') AS gap_start_date,
    date(order_date, '-1 day') AS gap_end_date,
    CAST(days_diff - 1 AS INTEGER) AS days_without_orders
FROM date_gaps
WHERE days_diff > 1
ORDER BY gap_start_date;

-- ============================================
-- 14. Best Practices for Gap Detection
-- ============================================

-- ✅ DO:
-- 1. Use appropriate method based on data size
-- 2. Consider using ROW_NUMBER() for simple cases
-- 3. Use LAG() for consecutive gap detection
-- 4. Use recursive CTE for complete gap lists
-- 5. Index the sequence column for performance

-- ❌ DON'T:
-- 1. Use inefficient methods for large datasets
-- 2. Generate unnecessarily large number sequences
-- 3. Ignore performance implications

-- ============================================
-- 15. Performance Considerations
-- ============================================

-- For large tables, consider:
-- 1. Limiting the range you check
-- 2. Using indexed columns
-- 3. Sampling instead of full scan
-- 4. Running during off-peak hours

-- Example: Check gaps only in recent range
WITH recent_orders AS (
    SELECT order_id
    FROM orders
    WHERE order_id >= (SELECT MAX(order_id) - 1000 FROM orders)
)
SELECT 
    order_id,
    LAG(order_id) OVER (ORDER BY order_id) AS prev_order_id
FROM recent_orders;

-- ============================================
-- 16. Practice Exercises
-- ============================================

-- Exercise 1: Find all gaps in employee_id sequence
-- Exercise 2: Find the first 10 missing order_ids
-- Exercise 3: Find date ranges with no sales (gaps > 7 days)
-- Exercise 4: Create a function/procedure to find next available ID

