-- ============================================
-- COMMON SQL BEST PRACTICES
-- ============================================

-- Database: practice_database.db
-- Purpose: Demonstrate SQL best practices and common patterns

-- ============================================
-- 1. Use Parameterized Queries
-- ============================================

-- ✅ GOOD: Parameterized (prevents SQL injection)
-- In application code:
-- SELECT * FROM employees WHERE employee_id = @employeeId;

-- ❌ BAD: String concatenation (SQL injection risk)
-- SELECT * FROM employees WHERE employee_id = ' + userId;

-- Example parameterized query pattern:
-- SELECT * FROM employees WHERE department_id = ? AND salary > ?;

-- ============================================
-- 2. Avoid SELECT *
-- ============================================

-- ❌ BAD: Selects all columns
-- SELECT * FROM employees;

-- ✅ GOOD: Specify only needed columns
SELECT 
    employee_id,
    first_name,
    last_name,
    salary
FROM employees
WHERE department_id = 1;

-- Benefits:
-- - Better performance (less data transferred)
-- - Clearer intent
-- - More resilient to schema changes

-- ============================================
-- 3. Use EXISTS instead of COUNT(*)
-- ============================================

-- ❌ BAD: Counts all rows
-- IF (SELECT COUNT(*) FROM orders WHERE customer_id = @id) > 0

-- ✅ GOOD: Stops at first match
-- IF EXISTS (SELECT 1 FROM orders WHERE customer_id = @id)

-- Example:
SELECT c.customer_name
FROM customers c
WHERE EXISTS (
    SELECT 1 
    FROM orders o 
    WHERE o.customer_id = c.customer_id
);

-- ============================================
-- 4. Use Appropriate Data Types
-- ============================================

-- ✅ GOOD: Use smallest appropriate type
CREATE TABLE IF NOT EXISTS example_good (
    id INTEGER PRIMARY KEY,
    status_code SMALLINT,  -- Instead of INTEGER
    price DECIMAL(10,2),    -- Instead of REAL
    created_date DATE,      -- Instead of DATETIME if time not needed
    description TEXT        -- Instead of VARCHAR(MAX)
);

-- ❌ BAD: Overly large types
-- CREATE TABLE example_bad (
--     id BIGINT,           -- When INT would suffice
--     status VARCHAR(255), -- When SMALLINT would work
--     price REAL           -- When DECIMAL is more appropriate
-- );

-- ============================================
-- 5. Index Strategy
-- ============================================

-- ✅ Index foreign keys
CREATE INDEX IF NOT EXISTS idx_orders_customer ON orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_orders_employee ON orders(employee_id);

-- ✅ Index frequently filtered columns
CREATE INDEX IF NOT EXISTS idx_employees_salary ON employees(salary);
CREATE INDEX IF NOT EXISTS idx_orders_date ON orders(order_date);

-- ❌ Don't over-index
-- Avoid indexing:
-- - Small tables
-- - Low cardinality columns (few unique values)
-- - Frequently updated columns (unless reads >> writes)

-- ============================================
-- 6. Avoid Functions in WHERE Clauses
-- ============================================

-- ❌ BAD: Function on indexed column (can't use index)
-- WHERE YEAR(order_date) = 2024
-- WHERE UPPER(first_name) = 'JOHN'
-- WHERE LENGTH(description) > 100

-- ✅ GOOD: Direct comparison (can use index)
SELECT * FROM orders
WHERE order_date >= '2024-01-01' AND order_date < '2025-01-01';

SELECT * FROM employees
WHERE first_name = 'John';  -- If case-sensitive needed, handle in application

-- ============================================
-- 7. Use UNION ALL instead of UNION
-- ============================================

-- UNION removes duplicates (slower)
-- UNION ALL is faster if duplicates don't matter

-- ❌ SLOWER: Removes duplicates
-- SELECT customer_id FROM orders
-- UNION
-- SELECT customer_id FROM returns;

-- ✅ FASTER: If duplicates are acceptable
SELECT customer_id FROM orders
UNION ALL
SELECT customer_id FROM returns;

-- Use UNION only when you need to remove duplicates

-- ============================================
-- 8. Limit Result Sets
-- ============================================

-- ✅ Use LIMIT/TOP appropriately
SELECT * FROM employees
ORDER BY salary DESC
LIMIT 10;

-- ✅ Implement pagination
SELECT * FROM orders
ORDER BY order_date DESC
LIMIT 20 OFFSET 40;  -- Page 3 (20 per page)

-- ❌ Don't fetch unnecessary data
-- SELECT * FROM large_table;  -- Without LIMIT

-- ============================================
-- 9. Use CTEs for Readability
-- ============================================

-- ✅ GOOD: Clear and readable
WITH high_earners AS (
    SELECT employee_id, salary
    FROM employees
    WHERE salary > 50000
),
dept_stats AS (
    SELECT 
        department_id,
        AVG(salary) AS avg_salary
    FROM employees
    GROUP BY department_id
)
SELECT 
    he.employee_id,
    he.salary,
    ds.avg_salary
FROM high_earners he
INNER JOIN dept_stats ds ON he.department_id = ds.department_id
WHERE he.salary > ds.avg_salary;

-- Better than nested subqueries for complex logic

-- ============================================
-- 10. Proper NULL Handling
-- ============================================

-- ✅ Use COALESCE for defaults
SELECT 
    customer_name,
    COALESCE(total_spent, 0) AS total_spent
FROM customers;

-- ✅ Use IS NULL / IS NOT NULL (not = NULL)
SELECT * FROM employees
WHERE manager_id IS NULL;

-- ❌ BAD: = NULL doesn't work
-- WHERE manager_id = NULL  -- Always returns NULL (false)

-- ✅ Use NULLIF for conditional NULL
SELECT 
    employee_id,
    NULLIF(salary, 0) AS salary  -- Converts 0 to NULL
FROM employees;

-- ============================================
-- 11. Use Appropriate JOIN Types
-- ============================================

-- ✅ Use INNER JOIN when you only want matches
SELECT e.first_name, d.department_name
FROM employees e
INNER JOIN departments d ON e.department_id = d.department_id;

-- ✅ Use LEFT JOIN when you want all from left table
SELECT d.department_name, COUNT(e.employee_id) AS emp_count
FROM departments d
LEFT JOIN employees e ON d.department_id = e.department_id
GROUP BY d.department_name;

-- ❌ Don't use RIGHT JOIN (use LEFT JOIN with reversed tables)

-- ============================================
-- 12. Avoid Cursors (Use Set-Based Operations)
-- ============================================

-- ❌ BAD: Row-by-row processing
-- Cursor to update each employee

-- ✅ GOOD: Set-based operation
UPDATE employees
SET salary = salary * 1.10
WHERE department_id = 1 AND salary < 50000;

-- Set-based is almost always faster

-- ============================================
-- 13. Use Transactions Appropriately
-- ============================================

-- ✅ Keep transactions short
BEGIN TRANSACTION;
-- Do work
COMMIT;

-- ✅ Handle errors
-- Use TRY-CATCH in SQL Server
-- Use savepoints in SQLite

-- ❌ Don't leave transactions open
-- ❌ Don't have user interaction in transactions

-- ============================================
-- 14. Normalize but Denormalize When Needed
-- ============================================

-- ✅ Normalize for data integrity
-- Separate tables for related but distinct entities

-- ✅ Denormalize for performance (with caution)
-- Add calculated columns if frequently accessed
-- Example: Add total_spent to customers table if frequently queried

-- ============================================
-- 15. Use Meaningful Names
-- ============================================

-- ✅ GOOD: Clear, descriptive names
CREATE TABLE customer_orders (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER,
    order_date DATE
);

-- ❌ BAD: Abbreviations, unclear names
-- CREATE TABLE cust_ord (ord_id INT, cust_id INT, ord_dt DATE);

-- ============================================
-- 16. Comment Complex Logic
-- ============================================

-- ✅ Add comments for complex queries
-- Find employees earning more than department average
WITH dept_avg AS (
    -- Calculate average salary per department
    SELECT 
        department_id,
        AVG(salary) AS avg_salary
    FROM employees
    GROUP BY department_id
)
SELECT 
    e.employee_id,
    e.salary,
    da.avg_salary
FROM employees e
INNER JOIN dept_avg da ON e.department_id = da.department_id
WHERE e.salary > da.avg_salary;

-- ============================================
-- 17. Avoid Implicit Conversions
-- ============================================

-- ❌ BAD: Implicit conversion
-- WHERE order_id = '123'  -- String to number

-- ✅ GOOD: Match data types
-- WHERE order_id = 123

-- ============================================
-- 18. Use CASE for Conditional Logic
-- ============================================

-- ✅ Clear conditional logic
SELECT 
    employee_id,
    first_name,
    salary,
    CASE 
        WHEN salary < 30000 THEN 'Low'
        WHEN salary < 50000 THEN 'Medium'
        WHEN salary < 70000 THEN 'High'
        ELSE 'Very High'
    END AS salary_category
FROM employees;

-- ============================================
-- 19. Optimize Subqueries
-- ============================================

-- ✅ Use JOINs when possible (usually faster)
SELECT e.first_name, d.department_name
FROM employees e
INNER JOIN departments d ON e.department_id = d.department_id;

-- Instead of:
-- SELECT first_name, 
--        (SELECT department_name FROM departments WHERE department_id = e.department_id)
-- FROM employees e;

-- ============================================
-- 20. Use DISTINCT Sparingly
-- ============================================

-- ❌ BAD: Unnecessary DISTINCT
-- SELECT DISTINCT customer_id FROM orders;

-- ✅ GOOD: Only when needed
-- If customer_id is already unique in result, don't use DISTINCT

-- Check if DISTINCT is actually needed:
SELECT customer_id FROM orders GROUP BY customer_id;  -- Often better

-- ============================================
-- 21. Practice Exercises
-- ============================================

-- Exercise 1: Rewrite a query using best practices
-- Exercise 2: Optimize a slow query
-- Exercise 3: Refactor nested subqueries to CTEs
-- Exercise 4: Add appropriate indexes for common queries

