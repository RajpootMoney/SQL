-- ============================================
-- ADVANCED SQL TOPICS
-- ============================================

-- Database: practice_database.db
-- Purpose: Demonstrate advanced SQL concepts

-- ============================================
-- 1. Common Table Expressions (CTEs)
-- ============================================

-- Basic CTE
WITH high_salary_employees AS (
    SELECT employee_id, first_name, salary
    FROM employees
    WHERE salary > 50000
)
SELECT * FROM high_salary_employees
ORDER BY salary DESC;

-- Multiple CTEs
WITH 
dept_totals AS (
    SELECT 
        department_id,
        SUM(salary) AS total_payroll
    FROM employees
    GROUP BY department_id
),
dept_avg AS (
    SELECT AVG(total_payroll) AS avg_payroll
    FROM dept_totals
)
SELECT 
    dt.department_id,
    dt.total_payroll,
    da.avg_payroll,
    dt.total_payroll - da.avg_payroll AS difference
FROM dept_totals dt
CROSS JOIN dept_avg da
WHERE dt.total_payroll > da.avg_payroll;

-- ============================================
-- 2. Recursive CTEs
-- ============================================

-- Generate number sequence
WITH RECURSIVE numbers(n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1 FROM numbers
    WHERE n < 100
)
SELECT n FROM numbers;

-- Hierarchical data (if you have manager relationships)
-- WITH RECURSIVE employee_hierarchy AS (
--     -- Base case: top-level managers
--     SELECT employee_id, first_name, manager_id, 1 AS level
--     FROM employees
--     WHERE manager_id IS NULL
--     
--     UNION ALL
--     
--     -- Recursive case: employees reporting to managers
--     SELECT e.employee_id, e.first_name, e.manager_id, eh.level + 1
--     FROM employees e
--     INNER JOIN employee_hierarchy eh ON e.manager_id = eh.employee_id
-- )
-- SELECT * FROM employee_hierarchy;

-- ============================================
-- 3. PIVOT (SQL Server) / Alternative in SQLite
-- ============================================

-- SQL Server PIVOT:
/*
SELECT * FROM (
    SELECT department_id, order_date, total_amount
    FROM orders o
    INNER JOIN employees e ON o.employee_id = e.employee_id
) AS SourceTable
PIVOT (
    SUM(total_amount)
    FOR department_id IN ([1], [2], [3])
) AS PivotTable;
*/

-- SQLite alternative using CASE:
SELECT 
    strftime('%Y-%m', order_date) AS order_month,
    SUM(CASE WHEN e.department_id = 1 THEN o.total_amount ELSE 0 END) AS dept1_sales,
    SUM(CASE WHEN e.department_id = 2 THEN o.total_amount ELSE 0 END) AS dept2_sales,
    SUM(CASE WHEN e.department_id = 3 THEN o.total_amount ELSE 0 END) AS dept3_sales,
    SUM(o.total_amount) AS total_sales
FROM orders o
INNER JOIN employees e ON o.employee_id = e.employee_id
GROUP BY strftime('%Y-%m', order_date)
ORDER BY order_month;

-- ============================================
-- 4. UNPIVOT (SQL Server) / Alternative
-- ============================================

-- Convert columns to rows
-- SQL Server:
/*
SELECT department, month, sales
FROM (
    SELECT dept1_sales, dept2_sales, dept3_sales, order_month
    FROM pivoted_data
) AS SourceTable
UNPIVOT (
    sales FOR department IN (dept1_sales, dept2_sales, dept3_sales)
) AS UnpivotTable;
*/

-- SQLite alternative using UNION ALL:
SELECT 'Dept1' AS department, order_month, dept1_sales AS sales
FROM monthly_sales
UNION ALL
SELECT 'Dept2' AS department, order_month, dept2_sales AS sales
FROM monthly_sales
UNION ALL
SELECT 'Dept3' AS department, order_month, dept3_sales AS sales
FROM monthly_sales;

-- ============================================
-- 5. MERGE Statement (SQL Server)
-- ============================================

-- Upsert operation (Insert or Update)
/*
MERGE employees AS target
USING (SELECT @employee_id, @first_name, @salary) AS source (employee_id, first_name, salary)
ON target.employee_id = source.employee_id
WHEN MATCHED THEN
    UPDATE SET first_name = source.first_name, salary = source.salary
WHEN NOT MATCHED THEN
    INSERT (employee_id, first_name, salary) 
    VALUES (source.employee_id, source.first_name, source.salary);
*/

-- SQLite alternative (INSERT OR REPLACE / INSERT ... ON CONFLICT):
INSERT OR REPLACE INTO employees (employee_id, first_name, last_name, salary, department_id)
VALUES (1, 'John', 'Doe', 55000, 1);

-- Or with ON CONFLICT (SQLite 3.24+):
-- INSERT INTO employees (employee_id, first_name, last_name, salary)
-- VALUES (1, 'John', 'Doe', 55000)
-- ON CONFLICT(employee_id) DO UPDATE SET
--     first_name = excluded.first_name,
--     salary = excluded.salary;

-- ============================================
-- 6. Dynamic SQL (Use with Caution)
-- ============================================

-- SQL Server example:
/*
DECLARE @sql NVARCHAR(MAX);
DECLARE @tableName NVARCHAR(100) = 'employees';
DECLARE @columnName NVARCHAR(100) = 'salary';

SET @sql = 'SELECT ' + @columnName + ' FROM ' + @tableName;
EXEC sp_executesql @sql;
*/

-- ⚠️ Security Risk: SQL Injection
-- Always validate and parameterize dynamic SQL

-- Better approach: Use parameterized queries
-- SELECT * FROM employees WHERE department_id = @deptId;

-- ============================================
-- 7. Query Hints (Use Sparingly)
-- ============================================

-- SQL Server hints (usually let optimizer decide):
/*
SELECT * FROM employees WITH (INDEX(idx_employees_salary))
WHERE salary > 50000;

SELECT * FROM employees WITH (FORCESEEK)
WHERE department_id = 1;
*/

-- ⚠️ Only use hints when optimizer makes poor choices
-- Usually indicates missing indexes or outdated statistics

-- ============================================
-- 8. Partitioning Strategies
-- ============================================

-- SQL Server table partitioning:
/*
CREATE PARTITION FUNCTION pf_order_date (DATE)
AS RANGE RIGHT FOR VALUES ('2024-01-01', '2025-01-01');

CREATE PARTITION SCHEME ps_order_date
AS PARTITION pf_order_date
TO (fg_2023, fg_2024, fg_2025);
*/

-- Benefits:
-- - Faster queries (partition elimination)
-- - Easier maintenance (drop old partitions)
-- - Better performance for large tables

-- ============================================
-- 9. Temporal Tables (SQL Server)
-- ============================================

-- Track history of changes:
/*
CREATE TABLE employees_temporal (
    employee_id INT PRIMARY KEY,
    first_name VARCHAR(50),
    salary DECIMAL(10,2),
    ValidFrom DATETIME2 GENERATED ALWAYS AS ROW START,
    ValidTo DATETIME2 GENERATED ALWAYS AS ROW END,
    PERIOD FOR SYSTEM_TIME (ValidFrom, ValidTo)
) WITH (SYSTEM_VERSIONING = ON);
*/

-- Query historical data:
-- SELECT * FROM employees_temporal
-- FOR SYSTEM_TIME AS OF '2024-01-01';

-- ============================================
-- 10. Full-Text Search
-- ============================================

-- SQL Server Full-Text:
/*
CREATE FULLTEXT CATALOG ft_catalog;
CREATE FULLTEXT INDEX ON products(product_name, description)
KEY INDEX PK_products
ON ft_catalog;

SELECT * FROM products
WHERE CONTAINS(product_name, 'laptop');
*/

-- SQLite FTS (Full-Text Search):
-- CREATE VIRTUAL TABLE products_fts USING fts5(product_name, description);
-- INSERT INTO products_fts SELECT product_id, product_name, description FROM products;
-- SELECT * FROM products_fts WHERE products_fts MATCH 'laptop';

-- ============================================
-- 11. JSON Functions (SQLite 3.9+)
-- ============================================

-- Extract JSON data
SELECT 
    json_extract('{"name": "John", "age": 30}', '$.name') AS name,
    json_extract('{"name": "John", "age": 30}', '$.age') AS age;

-- If you have JSON columns:
-- SELECT 
--     customer_id,
--     json_extract(customer_data, '$.email') AS email
-- FROM customers;

-- ============================================
-- 12. Common Table Expression with Window Functions
-- ============================================

-- Complex analysis using CTEs and window functions
WITH monthly_sales AS (
    SELECT 
        strftime('%Y-%m', order_date) AS order_month,
        SUM(total_amount) AS monthly_revenue
    FROM orders
    GROUP BY strftime('%Y-%m', order_date)
),
sales_with_stats AS (
    SELECT 
        order_month,
        monthly_revenue,
        LAG(monthly_revenue) OVER (ORDER BY order_month) AS prev_month_revenue,
        AVG(monthly_revenue) OVER (ORDER BY order_month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS moving_avg_3_months
    FROM monthly_sales
)
SELECT 
    order_month,
    monthly_revenue,
    prev_month_revenue,
    monthly_revenue - prev_month_revenue AS month_over_month_change,
    moving_avg_3_months,
    CASE 
        WHEN monthly_revenue > moving_avg_3_months THEN 'Above Average'
        ELSE 'Below Average'
    END AS performance
FROM sales_with_stats
ORDER BY order_month;

-- ============================================
-- 13. Query Optimization Techniques
-- ============================================

-- 1. Use covering indexes
-- 2. Update statistics regularly
-- 3. Consider query hints only when necessary
-- 4. Use appropriate join types
-- 5. Filter early (WHERE before JOIN when possible)

-- Example: Filter early
SELECT e.first_name, d.department_name
FROM employees e
INNER JOIN departments d ON e.department_id = d.department_id
WHERE e.salary > 50000;  -- Filter applied early

-- ============================================
-- 14. Error Handling Patterns
-- ============================================

-- SQL Server TRY-CATCH:
/*
BEGIN TRY
    BEGIN TRANSACTION;
    -- Your SQL here
    COMMIT;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK;
    -- Error handling
    SELECT ERROR_MESSAGE();
END CATCH
*/

-- SQLite: Use application-level error handling
-- Or use savepoints for partial rollback

-- ============================================
-- 15. Performance Monitoring
-- ============================================

-- SQL Server: Query Store, Extended Events
-- SQLite: EXPLAIN QUERY PLAN

-- Monitor slow queries
EXPLAIN QUERY PLAN
SELECT e.first_name, d.department_name
FROM employees e
INNER JOIN departments d ON e.department_id = d.department_id
WHERE e.salary > 50000;

-- ============================================
-- 16. Best Practices Summary
-- ============================================

-- ✅ DO:
-- - Use CTEs for complex queries
-- - Understand window functions
-- - Monitor query performance
-- - Use appropriate indexes
-- - Keep queries simple and readable

-- ❌ DON'T:
-- - Overuse dynamic SQL
-- - Use query hints unnecessarily
-- - Ignore execution plans
-- - Create overly complex queries
-- - Forget to update statistics

-- ============================================
-- 17. Practice Exercises
-- ============================================

-- Exercise 1: Create a recursive CTE to generate a date range
-- Exercise 2: Use window functions to calculate running totals
-- Exercise 3: Create a pivot query for monthly sales by department
-- Exercise 4: Optimize a complex query using CTEs

