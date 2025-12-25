-- ============================================
-- WHERE vs HAVING - Examples and Differences
-- ============================================

-- Database: practice_database.db
-- Purpose: Demonstrate the difference between WHERE and HAVING clauses

-- ============================================
-- 1. WHERE Clause - Filtering Rows
-- ============================================

-- WHERE filters rows BEFORE grouping/aggregation
-- Cannot use aggregate functions in WHERE

-- Example: Filter employees before grouping
SELECT 
    d.department_name,
    COUNT(e.employee_id) AS employee_count,
    AVG(e.salary) AS avg_salary
FROM departments d
INNER JOIN employees e ON d.department_id = e.department_id
WHERE e.salary > 40000  -- Filter individual rows
GROUP BY d.department_id, d.department_name;

-- Example: Filter orders by date before aggregating
SELECT 
    c.customer_name,
    COUNT(o.order_id) AS order_count,
    SUM(o.total_amount) AS total_spent
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_date >= '2024-01-01'  -- Filter rows before grouping
GROUP BY c.customer_id, c.customer_name;

-- ============================================
-- 2. HAVING Clause - Filtering Groups
-- ============================================

-- HAVING filters groups AFTER grouping/aggregation
-- Can use aggregate functions in HAVING

-- Example: Filter departments with more than 3 employees
SELECT 
    d.department_name,
    COUNT(e.employee_id) AS employee_count
FROM departments d
LEFT JOIN employees e ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
HAVING COUNT(e.employee_id) > 3;  -- Filter groups using aggregate

-- Example: Filter customers with total spending > $500
SELECT 
    c.customer_name,
    COUNT(o.order_id) AS order_count,
    SUM(o.total_amount) AS total_spent
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING SUM(o.total_amount) > 500;  -- Filter on aggregated value

-- ============================================
-- 3. Using WHERE and HAVING Together
-- ============================================

-- Best Practice: Use WHERE to filter rows, HAVING to filter groups

-- Example: Filter employees by salary, then filter departments by count
SELECT 
    d.department_name,
    COUNT(e.employee_id) AS employee_count,
    AVG(e.salary) AS avg_salary
FROM departments d
INNER JOIN employees e ON d.department_id = e.department_id
WHERE e.salary > 30000  -- Filter rows first (more efficient)
GROUP BY d.department_id, d.department_name
HAVING COUNT(e.employee_id) >= 2;  -- Then filter groups

-- Example: Complex filtering with both WHERE and HAVING
SELECT 
    p.product_name,
    COUNT(oi.order_item_id) AS times_ordered,
    SUM(oi.quantity) AS total_quantity,
    AVG(oi.unit_price) AS avg_price
FROM products p
INNER JOIN order_items oi ON p.product_id = oi.product_id
INNER JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_date >= '2024-01-01'  -- Filter recent orders
GROUP BY p.product_id, p.product_name
HAVING SUM(oi.quantity) > 50  -- Filter products with high quantity
ORDER BY total_quantity DESC;

-- ============================================
-- 4. Common Mistakes
-- ============================================

-- MISTAKE: Using aggregate function in WHERE
-- This will cause an error:
-- SELECT department_id, COUNT(*) 
-- FROM employees 
-- WHERE COUNT(*) > 5  -- ERROR: Cannot use aggregate in WHERE
-- GROUP BY department_id;

-- CORRECT: Use HAVING instead
SELECT 
    d.department_id,
    d.department_name,
    COUNT(e.employee_id) AS employee_count
FROM departments d
LEFT JOIN employees e ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
HAVING COUNT(e.employee_id) > 5;  -- CORRECT

-- MISTAKE: Using non-aggregate column in HAVING without GROUP BY
-- This works but is inefficient:
SELECT 
    customer_id,
    SUM(total_amount) AS total_spent
FROM orders
GROUP BY customer_id
HAVING customer_id > 10;  -- Should use WHERE instead

-- CORRECT: Use WHERE for non-aggregate conditions
SELECT 
    customer_id,
    SUM(total_amount) AS total_spent
FROM orders
WHERE customer_id > 10  -- More efficient
GROUP BY customer_id;

-- ============================================
-- 5. Performance Considerations
-- ============================================

-- WHERE is more efficient because it filters before grouping
-- HAVING filters after grouping, so more rows are processed

-- LESS EFFICIENT: Filtering in HAVING
SELECT 
    d.department_name,
    COUNT(e.employee_id) AS employee_count
FROM departments d
LEFT JOIN employees e ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
HAVING d.department_name LIKE 'Sales%';  -- Filtering after grouping

-- MORE EFFICIENT: Filtering in WHERE
SELECT 
    d.department_name,
    COUNT(e.employee_id) AS employee_count
FROM departments d
LEFT JOIN employees e ON d.department_id = e.department_id
WHERE d.department_name LIKE 'Sales%'  -- Filter before grouping
GROUP BY d.department_id, d.department_name;

-- ============================================
-- 6. Complex WHERE Conditions
-- ============================================

-- Multiple conditions with AND/OR
SELECT 
    e.first_name,
    e.last_name,
    e.salary,
    d.department_name
FROM employees e
INNER JOIN departments d ON e.department_id = d.department_id
WHERE (e.salary > 50000 AND d.department_name = 'Sales')
   OR (e.salary > 60000 AND d.department_name = 'IT')
ORDER BY e.salary DESC;

-- Using IN clause
SELECT 
    c.customer_name,
    COUNT(o.order_id) AS order_count
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_date IN (
    SELECT DISTINCT order_date 
    FROM orders 
    WHERE order_date >= '2024-01-01'
)
GROUP BY c.customer_id, c.customer_name;

-- Using EXISTS
SELECT 
    c.customer_name
FROM customers c
WHERE EXISTS (
    SELECT 1 
    FROM orders o 
    WHERE o.customer_id = c.customer_id 
    AND o.total_amount > 1000
);

-- ============================================
-- 7. Complex HAVING Conditions
-- ============================================

-- Multiple aggregate conditions
SELECT 
    d.department_name,
    COUNT(e.employee_id) AS employee_count,
    AVG(e.salary) AS avg_salary,
    SUM(e.salary) AS total_payroll
FROM departments d
LEFT JOIN employees e ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
HAVING COUNT(e.employee_id) > 2 
   AND AVG(e.salary) > 40000
ORDER BY avg_salary DESC;

-- Comparing aggregates
SELECT 
    c.customer_name,
    COUNT(o.order_id) AS order_count,
    AVG(o.total_amount) AS avg_order_value,
    MAX(o.total_amount) AS max_order_value
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING MAX(o.total_amount) > AVG(o.total_amount) * 2;  -- Max is 2x average

-- ============================================
-- 8. WHERE with Subqueries
-- ============================================

-- Example: Employees earning more than department average
SELECT 
    e1.employee_id,
    e1.first_name,
    e1.salary,
    d.department_name
FROM employees e1
INNER JOIN departments d ON e1.department_id = d.department_id
WHERE e1.salary > (
    SELECT AVG(e2.salary)
    FROM employees e2
    WHERE e2.department_id = e1.department_id
)
ORDER BY e1.salary DESC;

-- ============================================
-- 9. HAVING with Subqueries
-- ============================================

-- Example: Departments with employee count above overall average
SELECT 
    d.department_name,
    COUNT(e.employee_id) AS employee_count
FROM departments d
LEFT JOIN employees e ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
HAVING COUNT(e.employee_id) > (
    SELECT AVG(dept_count)
    FROM (
        SELECT COUNT(*) AS dept_count
        FROM employees
        GROUP BY department_id
    ) dept_counts
)
ORDER BY employee_count DESC;

-- ============================================
-- 10. Best Practices Summary
-- ============================================

-- ✅ DO: Use WHERE for filtering individual rows
SELECT * FROM employees WHERE salary > 50000;

-- ✅ DO: Use HAVING for filtering aggregated groups
SELECT department_id, COUNT(*) 
FROM employees 
GROUP BY department_id 
HAVING COUNT(*) > 5;

-- ✅ DO: Use both WHERE and HAVING together
SELECT 
    department_id,
    AVG(salary) AS avg_salary
FROM employees
WHERE salary > 30000  -- Filter rows
GROUP BY department_id
HAVING AVG(salary) > 50000;  -- Filter groups

-- ❌ DON'T: Use aggregate functions in WHERE
-- WHERE COUNT(*) > 5  -- ERROR

-- ❌ DON'T: Use HAVING for non-aggregate conditions (use WHERE instead)
-- HAVING department_id = 1  -- Should be in WHERE

-- ============================================
-- 11. Practice Exercises
-- ============================================

-- Exercise 1: Find departments with average salary > 50000, 
--             but only include employees with salary > 30000

-- Exercise 2: Get customers who placed orders in 2024 
--             and have total spending > 1000

-- Exercise 3: Find products ordered more than 10 times 
--             in the last 6 months

-- Exercise 4: List employees earning more than their 
--             department's average salary

