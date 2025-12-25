-- ============================================
-- JOIN OPERATIONS - Examples and Best Practices
-- ============================================

-- Database: practice_database.db
-- Purpose: Demonstrate various JOIN types and their use cases

-- ============================================
-- 1. INNER JOIN
-- ============================================
-- Returns only rows that have matching values in both tables

-- Example: Get employees with their department names
SELECT 
    e.employee_id,
    e.first_name,
    e.last_name,
    e.salary,
    d.department_name
FROM employees e
INNER JOIN departments d ON e.department_id = d.department_id;

-- Example: Get orders with customer and product information
SELECT 
    o.order_id,
    o.order_date,
    c.customer_name,
    p.product_name,
    oi.quantity,
    oi.unit_price,
    (oi.quantity * oi.unit_price) AS line_total
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p ON oi.product_id = p.product_id;

-- ============================================
-- 2. LEFT JOIN (LEFT OUTER JOIN)
-- ============================================
-- Returns all rows from left table + matching rows from right
-- NULL values for non-matching right table rows

-- Example: Get all employees, including those without departments
SELECT 
    e.employee_id,
    e.first_name,
    e.last_name,
    d.department_name
FROM employees e
LEFT JOIN departments d ON e.department_id = d.department_id;

-- Example: Find employees who haven't placed any orders
SELECT 
    e.employee_id,
    e.first_name,
    e.last_name
FROM employees e
LEFT JOIN orders o ON e.employee_id = o.employee_id
WHERE o.order_id IS NULL;

-- Example: Get all customers with their order counts (including zero)
SELECT 
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) AS order_count,
    COALESCE(SUM(o.total_amount), 0) AS total_spent
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name;

-- ============================================
-- 3. RIGHT JOIN (RIGHT OUTER JOIN)
-- ============================================
-- Returns all rows from right table + matching rows from left
-- Note: SQLite doesn't support RIGHT JOIN, use LEFT JOIN with reversed tables

-- Example: Get all departments, including those without employees
-- In SQLite, we reverse the tables:
SELECT 
    d.department_id,
    d.department_name,
    e.employee_id,
    e.first_name
FROM employees e
RIGHT JOIN departments d ON e.department_id = d.department_id;

-- SQLite alternative (LEFT JOIN with reversed order):
SELECT 
    d.department_id,
    d.department_name,
    e.employee_id,
    e.first_name
FROM departments d
LEFT JOIN employees e ON d.department_id = e.department_id;

-- ============================================
-- 4. FULL OUTER JOIN
-- ============================================
-- Returns all rows from both tables
-- Note: SQLite doesn't support FULL OUTER JOIN, use UNION of LEFT JOINs

-- Example: Get all employees and all departments
SELECT 
    COALESCE(e.department_id, d.department_id) AS department_id,
    d.department_name,
    e.employee_id,
    e.first_name
FROM employees e
LEFT JOIN departments d ON e.department_id = d.department_id

UNION

SELECT 
    COALESCE(e.department_id, d.department_id) AS department_id,
    d.department_name,
    e.employee_id,
    e.first_name
FROM departments d
LEFT JOIN employees e ON d.department_id = e.department_id;

-- ============================================
-- 5. CROSS JOIN
-- ============================================
-- Cartesian product: every row from first table with every row from second

-- Example: Generate all possible combinations
SELECT 
    d.department_name,
    p.product_name
FROM departments d
CROSS JOIN products p;

-- Practical use: Generate date ranges
-- (Requires a numbers/date table in real scenarios)

-- ============================================
-- 6. SELF JOIN
-- ============================================
-- Joining a table to itself

-- Example: Find employees who earn more than their manager
-- (Assuming we have a manager_id column)
SELECT 
    e.employee_id,
    e.first_name AS employee_name,
    e.salary AS employee_salary,
    m.first_name AS manager_name,
    m.salary AS manager_salary
FROM employees e
INNER JOIN employees m ON e.manager_id = m.employee_id
WHERE e.salary > m.salary;

-- Example: Find employees in the same department
SELECT 
    e1.employee_id AS emp1_id,
    e1.first_name AS emp1_name,
    e2.employee_id AS emp2_id,
    e2.first_name AS emp2_name,
    d.department_name
FROM employees e1
INNER JOIN employees e2 ON e1.department_id = e2.department_id
INNER JOIN departments d ON e1.department_id = d.department_id
WHERE e1.employee_id < e2.employee_id;  -- Avoid duplicates and self-pairs

-- ============================================
-- 7. MULTIPLE JOINs
-- ============================================
-- Joining multiple tables

-- Example: Complex join across multiple tables
SELECT 
    c.customer_name,
    o.order_date,
    p.product_name,
    oi.quantity,
    oi.unit_price,
    (oi.quantity * oi.unit_price) AS line_total,
    e.first_name AS sales_rep_name
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p ON oi.product_id = p.product_id
LEFT JOIN employees e ON o.employee_id = e.employee_id
ORDER BY o.order_date DESC, c.customer_name;

-- ============================================
-- 8. JOIN with Aggregations
-- ============================================

-- Example: Department sales summary
SELECT 
    d.department_name,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(oi.order_item_id) AS total_items,
    SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM departments d
LEFT JOIN employees e ON d.department_id = e.department_id
LEFT JOIN orders o ON e.employee_id = o.employee_id
LEFT JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY d.department_id, d.department_name
ORDER BY total_revenue DESC;

-- ============================================
-- 9. JOIN Best Practices Examples
-- ============================================

-- GOOD: Explicit JOIN syntax with aliases
SELECT 
    e.first_name,
    d.department_name
FROM employees e
INNER JOIN departments d ON e.department_id = d.department_id;

-- BAD: Old-style comma join (avoid this)
-- SELECT e.first_name, d.department_name
-- FROM employees e, departments d
-- WHERE e.department_id = d.department_id;

-- GOOD: Using appropriate JOIN type
-- When you need all employees (even without departments), use LEFT JOIN
SELECT 
    e.employee_id,
    e.first_name,
    COALESCE(d.department_name, 'No Department') AS department_name
FROM employees e
LEFT JOIN departments d ON e.department_id = d.department_id;

-- GOOD: Join on indexed columns (department_id should be indexed)
-- This is faster than joining on non-indexed columns

-- ============================================
-- 10. JOIN Performance Tips
-- ============================================

-- Tip 1: Join order matters (smaller tables first can help)
-- Tip 2: Use WHERE to filter before joining when possible
SELECT 
    e.first_name,
    d.department_name
FROM employees e
INNER JOIN departments d ON e.department_id = d.department_id
WHERE e.salary > 50000;  -- Filter early

-- Tip 3: Use EXISTS instead of JOIN when you only need to check existence
-- Instead of:
-- SELECT DISTINCT c.customer_id FROM customers c
-- INNER JOIN orders o ON c.customer_id = o.customer_id;

-- Use:
SELECT customer_id 
FROM customers c
WHERE EXISTS (
    SELECT 1 FROM orders o 
    WHERE o.customer_id = c.customer_id
);

-- ============================================
-- 11. Conditional JOINs
-- ============================================

-- Example: Join with additional conditions
SELECT 
    e.employee_id,
    e.first_name,
    o.order_id,
    o.order_date
FROM employees e
LEFT JOIN orders o ON e.employee_id = o.employee_id 
    AND o.order_date >= '2024-01-01'  -- Condition in JOIN, not WHERE
WHERE e.department_id = 1;

-- Note: Condition in JOIN vs WHERE makes a difference with LEFT JOIN
-- JOIN condition: Applied during join (affects which rows are joined)
-- WHERE condition: Applied after join (filters final result)

-- ============================================
-- 12. Practice Exercises
-- ============================================

-- Exercise 1: Find all products that have never been ordered
-- Exercise 2: Get customer order history with employee who processed it
-- Exercise 3: Find departments with no employees
-- Exercise 4: Get top 5 customers by total order value with their details

