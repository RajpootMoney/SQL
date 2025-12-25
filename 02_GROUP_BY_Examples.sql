-- ============================================
Use practice_database.db
-- GROUP BY AND AGGREGATIONS - Examples
-- ============================================

-- Database: practice_database.db
-- Purpose: Demonstrate GROUP BY, aggregate functions, and aggregations

-- ============================================
-- 1. Basic GROUP BY
-- ============================================
-- Example: Count employees per department
SELECT 
    d.department_name,
    COUNT(e.employee_id) AS employee_count
FROM departments d
LEFT JOIN employees e ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
ORDER BY employee_count DESC;

-- Example: Average salary per department
SELECT 
    d.department_name,
    COUNT(e.employee_id) AS employee_count,
    AVG(e.salary) AS avg_salary,
    MIN(e.salary) AS min_salary,
    MAX(e.salary) AS max_salary,
    SUM(e.salary) AS total_payroll
FROM departments d
LEFT JOIN employees e ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
ORDER BY avg_salary DESC;

-- ============================================
-- 2. Multiple Columns in GROUP BY
-- ============================================

-- Example: Sales by department and year
SELECT 
    d.department_name,
    strftime('%Y', o.order_date) AS order_year,
    COUNT(o.order_id) AS order_count,
    SUM(o.total_amount) AS total_revenue
FROM departments d
INNER JOIN employees e ON d.department_id = e.department_id
INNER JOIN orders o ON e.employee_id = o.employee_id
GROUP BY d.department_id, d.department_name, strftime('%Y', o.order_date)
ORDER BY d.department_name, order_year;

-- Example: Product sales by customer and product
SELECT 
    c.customer_name,
    p.product_name,
    SUM(oi.quantity) AS total_quantity,
    SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p ON oi.product_id = p.product_id
GROUP BY c.customer_id, c.customer_name, p.product_id, p.product_name
HAVING SUM(oi.quantity) > 10  -- Filter aggregated results
ORDER BY total_revenue DESC;

-- ============================================
-- 3. Aggregate Functions
-- ============================================

-- COUNT variations
SELECT 
    COUNT(*) AS total_rows,                    -- Count all rows (including NULLs)
    COUNT(employee_id) AS total_employees,     -- Count non-NULL values
    COUNT(DISTINCT department_id) AS dept_count -- Count distinct values
FROM employees;

-- SUM and AVG
SELECT 
    d.department_name,
    SUM(e.salary) AS total_salary,
    AVG(e.salary) AS avg_salary,
    ROUND(AVG(e.salary), 2) AS avg_salary_rounded
FROM departments d
LEFT JOIN employees e ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name;

-- MIN and MAX
SELECT 
    p.product_name,
    MIN(oi.unit_price) AS min_price,
    MAX(oi.unit_price) AS max_price,
    AVG(oi.unit_price) AS avg_price
FROM products p
INNER JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name;

-- ============================================
-- 4. GROUP BY with JOINs
-- ============================================

-- Example: Customer order summary
SELECT 
    c.customer_id,
    c.customer_name,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(oi.order_item_id) AS total_items,
    SUM(o.total_amount) AS total_spent,
    AVG(o.total_amount) AS avg_order_value,
    MIN(o.order_date) AS first_order_date,
    MAX(o.order_date) AS last_order_date
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
LEFT JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spent DESC;

-- ============================================
-- 5. GROUP BY with CASE Statements
-- ============================================

-- Example: Categorize employees by salary ranges
SELECT 
    CASE 
        WHEN e.salary < 30000 THEN 'Low'
        WHEN e.salary < 50000 THEN 'Medium'
        WHEN e.salary < 70000 THEN 'High'
        ELSE 'Very High'
    END AS salary_category,
    COUNT(*) AS employee_count,
    AVG(e.salary) AS avg_salary
FROM employees e
GROUP BY 
    CASE 
        WHEN e.salary < 30000 THEN 'Low'
        WHEN e.salary < 50000 THEN 'Medium'
        WHEN e.salary < 70000 THEN 'High'
        ELSE 'Very High'
    END
ORDER BY avg_salary;

-- Example: Sales by month
SELECT 
    strftime('%Y-%m', order_date) AS order_month,
    COUNT(*) AS order_count,
    SUM(total_amount) AS monthly_revenue
FROM orders
GROUP BY strftime('%Y-%m', order_date)
ORDER BY order_month;

-- ============================================
-- 6. GROUP BY with String Aggregation
-- ============================================

-- SQLite: GROUP_CONCAT
-- Example: List all employees in each department
SELECT 
    d.department_name,
    COUNT(e.employee_id) AS employee_count,
    GROUP_CONCAT(e.first_name || ' ' || e.last_name, ', ') AS employee_list
FROM departments d
LEFT JOIN employees e ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name;

-- Example: Products ordered together
SELECT 
    o.order_id,
    GROUP_CONCAT(p.product_name, ' | ') AS products_ordered
FROM orders o
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p ON oi.product_id = p.product_id
GROUP BY o.order_id;

-- ============================================
-- 7. Filtering Groups with HAVING
-- ============================================

-- Example: Departments with more than 5 employees
SELECT 
    d.department_name,
    COUNT(e.employee_id) AS employee_count
FROM departments d
INNER JOIN employees e ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
HAVING COUNT(e.employee_id) > 5
ORDER BY employee_count DESC;

-- Example: Customers who spent more than $1000
SELECT 
    c.customer_name,
    COUNT(o.order_id) AS order_count,
    SUM(o.total_amount) AS total_spent
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING SUM(o.total_amount) > 1000
ORDER BY total_spent DESC;

-- Example: Products with average order quantity > 5
SELECT 
    p.product_name,
    COUNT(oi.order_item_id) AS times_ordered,
    AVG(oi.quantity) AS avg_quantity,
    SUM(oi.quantity) AS total_quantity
FROM products p
INNER JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
HAVING AVG(oi.quantity) > 5
ORDER BY avg_quantity DESC;

-- ============================================
-- 8. GROUP BY with Subqueries
-- ============================================

-- Example: Departments with above-average employee count
SELECT 
    d.department_name,
    COUNT(e.employee_id) AS employee_count
FROM departments d
LEFT JOIN employees e ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
HAVING COUNT(e.employee_id) > (
    SELECT AVG(emp_count)
    FROM (
        SELECT COUNT(*) AS emp_count
        FROM employees
        GROUP BY department_id
    ) dept_counts
)
ORDER BY employee_count DESC;

-- ============================================
-- 9. ROLLUP (SQLite doesn't support, but concept shown)
-- ============================================

-- In SQL Server, you can use ROLLUP for subtotals:
-- SELECT department_id, COUNT(*) 
-- FROM employees 
-- GROUP BY ROLLUP(department_id);

-- SQLite alternative: Use UNION to get subtotals
SELECT 
    COALESCE(CAST(d.department_id AS TEXT), 'All Departments') AS department,
    COUNT(e.employee_id) AS employee_count,
    SUM(e.salary) AS total_salary
FROM departments d
LEFT JOIN employees e ON d.department_id = e.department_id
GROUP BY d.department_id

UNION ALL

SELECT 
    'All Departments' AS department,
    COUNT(*) AS employee_count,
    SUM(salary) AS total_salary
FROM employees;

-- ============================================
-- 10. GROUP BY Best Practices
-- ============================================

-- GOOD: Include all non-aggregated columns in GROUP BY
SELECT 
    d.department_id,
    d.department_name,  -- Must be in GROUP BY
    COUNT(e.employee_id) AS emp_count
FROM departments d
LEFT JOIN employees e ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name;

-- GOOD: Use HAVING for filtering aggregated results
SELECT 
    customer_id,
    SUM(total_amount) AS total_spent
FROM orders
GROUP BY customer_id
HAVING SUM(total_amount) > 500;  -- Filter groups

-- GOOD: Use WHERE to filter before grouping (more efficient)
SELECT 
    d.department_name,
    AVG(e.salary) AS avg_salary
FROM departments d
INNER JOIN employees e ON d.department_id = e.department_id
WHERE e.salary > 30000  -- Filter rows before grouping
GROUP BY d.department_id, d.department_name;

-- ============================================
-- 11. NULL Handling in Aggregations
-- ============================================

-- COUNT(*) counts all rows including NULLs
-- COUNT(column) counts only non-NULL values
-- Other aggregates (SUM, AVG, etc.) ignore NULLs

SELECT 
    d.department_name,
    COUNT(*) AS total_rows,              -- Includes NULL employees
    COUNT(e.employee_id) AS emp_count,    -- Excludes NULL employees
    AVG(e.salary) AS avg_salary,          -- NULLs ignored
    SUM(COALESCE(e.salary, 0)) AS total_salary  -- Handle NULLs explicitly
FROM departments d
LEFT JOIN employees e ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name;

-- ============================================
-- 12. Practice Exercises
-- ============================================

-- Exercise 1: Find the department with the highest average salary
-- Exercise 2: Get monthly sales totals for the last 12 months
-- Exercise 3: Find products that have been ordered more than 20 times
-- Exercise 4: Calculate the percentage of total sales for each customer
-- Exercise 5: Get the top 3 customers by order count per department

