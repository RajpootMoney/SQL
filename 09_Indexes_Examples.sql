-- ============================================
-- INDEXES - Clustered vs Non-Clustered
-- ============================================

-- Database: practice_database.db
-- Purpose: Demonstrate index creation and usage

-- Note: SQLite uses a different indexing model than SQL Server
-- This file covers both concepts

-- ============================================
-- 1. Understanding Indexes
-- ============================================

-- Indexes improve query performance by providing fast data access
-- Trade-off: Faster reads, slower writes, additional storage

-- ============================================
-- 2. Clustered Index (SQL Server Concept)
-- ============================================

-- Clustered Index:
-- - Defines the physical order of data in the table
-- - Only ONE per table
-- - Data rows are stored in index order
-- - Primary key is typically clustered
-- - Fast for range queries
-- - Slower for inserts (must maintain order)

-- SQL Server Example:
/*
CREATE TABLE employees (
    employee_id INT PRIMARY KEY CLUSTERED,  -- Clustered index
    first_name VARCHAR(50),
    salary DECIMAL(10,2)
);
*/

-- ============================================
-- 3. Non-Clustered Index
-- ============================================

-- Non-Clustered Index:
-- - Separate structure from table data
-- - Multiple per table allowed
-- - Contains pointers to data rows
-- - Faster for inserts
-- - Requires additional lookup for data
-- - Can include additional columns (covering index)

-- SQL Server Example:
/*
CREATE NONCLUSTERED INDEX IX_Employees_Salary 
ON employees(salary);

CREATE NONCLUSTERED INDEX IX_Employees_Department_Salary
ON employees(department_id, salary)
INCLUDE (first_name, last_name);  -- Covering index
*/

-- ============================================
-- 4. SQLite Indexes (Different Model)
-- ============================================

-- SQLite uses B-tree indexes
-- Primary key creates implicit index
-- All indexes are essentially non-clustered

-- Create simple index
CREATE INDEX IF NOT EXISTS idx_employees_department 
ON employees(department_id);

-- Create composite index
CREATE INDEX IF NOT EXISTS idx_employees_dept_salary 
ON employees(department_id, salary);

-- Create unique index
CREATE UNIQUE INDEX IF NOT EXISTS idx_employees_email 
ON employees(email);

-- ============================================
-- 5. When to Create Indexes
-- ============================================

-- ✅ Create indexes on:
-- - Foreign keys (for joins)
-- - Columns in WHERE clauses
-- - Columns in JOIN conditions
-- - Columns in ORDER BY
-- - Columns used for filtering frequently

-- Example: Index on foreign key
CREATE INDEX IF NOT EXISTS idx_orders_customer 
ON orders(customer_id);

CREATE INDEX IF NOT EXISTS idx_orders_employee 
ON orders(employee_id);

-- Example: Index on filtered column
CREATE INDEX IF NOT EXISTS idx_employees_salary 
ON employees(salary);

-- Example: Index for sorting
CREATE INDEX IF NOT EXISTS idx_orders_date 
ON orders(order_date);

-- ============================================
-- 6. Composite Indexes
-- ============================================

-- Multiple columns in one index
-- Column order matters! (most selective first)

-- Good: Most selective column first
CREATE INDEX IF NOT EXISTS idx_orders_customer_date 
ON orders(customer_id, order_date);

-- This index can be used for:
-- - WHERE customer_id = ?
-- - WHERE customer_id = ? AND order_date = ?
-- - ORDER BY customer_id, order_date
-- But NOT for: WHERE order_date = ? (without customer_id)

-- ============================================
-- 7. Covering Index
-- ============================================

-- Index that contains all columns needed for a query
-- Avoids table lookup (index-only scan)

-- SQL Server:
/*
CREATE NONCLUSTERED INDEX IX_Covering
ON employees(department_id, salary)
INCLUDE (first_name, last_name);
-- Query can be satisfied entirely from index
*/

-- SQLite: Include columns in index
CREATE INDEX IF NOT EXISTS idx_employees_covering 
ON employees(department_id, salary, first_name, last_name);

-- Query that uses covering index:
-- SELECT first_name, last_name, salary
-- FROM employees
-- WHERE department_id = 1 AND salary > 50000;

-- ============================================
-- 8. Index on Expressions (SQLite)
-- ============================================

-- SQLite supports indexes on expressions
CREATE INDEX IF NOT EXISTS idx_employees_name_lower 
ON employees(LOWER(first_name || ' ' || last_name));

-- ============================================
-- 9. Partial Indexes (SQLite)
-- ============================================

-- Index only on subset of rows
CREATE INDEX IF NOT EXISTS idx_employees_high_salary 
ON employees(salary) 
WHERE salary > 50000;

-- Useful for frequently queried subsets

-- ============================================
-- 10. Index Maintenance
-- ============================================

-- Check index usage (SQLite)
-- Note: SQLite doesn't have built-in index usage stats
-- Use EXPLAIN QUERY PLAN to see if index is used

EXPLAIN QUERY PLAN
SELECT * FROM employees WHERE department_id = 1;

-- Rebuild indexes (SQL Server)
/*
ALTER INDEX ALL ON employees REBUILD;
UPDATE STATISTICS employees;
*/

-- SQLite: ANALYZE command updates statistics
ANALYZE;

-- ============================================
-- 11. When NOT to Create Indexes
-- ============================================

-- ❌ Don't index:
-- - Small tables (< 1000 rows)
-- - Columns with few unique values (low cardinality)
-- - Frequently updated columns (unless reads >> writes)
-- - Columns rarely used in queries
-- - Too many indexes (slows inserts/updates)

-- Example: Don't index boolean/bit columns
-- CREATE INDEX ON table(is_active);  -- Usually not worth it

-- ============================================
-- 12. Index Best Practices
-- ============================================

-- ✅ DO:
-- 1. Index foreign keys
CREATE INDEX IF NOT EXISTS idx_order_items_order 
ON order_items(order_id);

CREATE INDEX IF NOT EXISTS idx_order_items_product 
ON order_items(product_id);

-- 2. Index frequently filtered columns
CREATE INDEX IF NOT EXISTS idx_products_category 
ON products(category);

-- 3. Consider composite indexes for multi-column filters
CREATE INDEX IF NOT EXISTS idx_orders_customer_date 
ON orders(customer_id, order_date);

-- 4. Monitor index usage and remove unused indexes

-- ❌ DON'T:
-- 1. Create indexes on every column
-- 2. Ignore index maintenance
-- 3. Create indexes without analyzing query patterns
-- 4. Use functions on indexed columns in WHERE

-- ============================================
-- 13. Index Performance Examples
-- ============================================

-- Without index (table scan):
EXPLAIN QUERY PLAN
SELECT * FROM employees WHERE salary > 50000;
-- Result: SCAN TABLE employees

-- With index:
CREATE INDEX IF NOT EXISTS idx_employees_salary ON employees(salary);
EXPLAIN QUERY PLAN
SELECT * FROM employees WHERE salary > 50000;
-- Result: SEARCH TABLE employees USING INDEX idx_employees_salary

-- ============================================
-- 14. Index on Multiple Tables
-- ============================================

-- Indexes for common join patterns
CREATE INDEX IF NOT EXISTS idx_employees_dept 
ON employees(department_id);

CREATE INDEX IF NOT EXISTS idx_orders_customer 
ON orders(customer_id);

CREATE INDEX IF NOT EXISTS idx_orders_employee 
ON orders(employee_id);

CREATE INDEX IF NOT EXISTS idx_order_items_order 
ON order_items(order_id);

CREATE INDEX IF NOT EXISTS idx_order_items_product 
ON order_items(product_id);

-- ============================================
-- 15. Dropping Indexes
-- ============================================

-- Drop index if no longer needed
-- DROP INDEX IF EXISTS idx_employees_old_index;

-- ============================================
-- 16. Index Statistics
-- ============================================

-- SQLite: Update statistics
ANALYZE employees;
ANALYZE orders;
ANALYZE;  -- Analyze all tables

-- This helps query optimizer choose best indexes

-- ============================================
-- 17. Clustered vs Non-Clustered Summary
-- ============================================

-- Clustered Index:
-- - One per table
-- - Physical data order
-- - Fast for range queries
-- - Slower inserts

-- Non-Clustered Index:
-- - Multiple per table
-- - Separate structure
-- - Faster inserts
-- - Additional lookup needed

-- ============================================
-- 18. Practice Exercises
-- ============================================

-- Exercise 1: Create indexes for common query patterns
-- Exercise 2: Analyze query plans before and after adding indexes
-- Exercise 3: Identify missing indexes from slow queries
-- Exercise 4: Create covering indexes for frequently run queries

