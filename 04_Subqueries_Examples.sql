-- ============================================
-- SUBQUERIES - Examples and Best Practices
-- ============================================

-- Database: practice_database.db
-- Purpose: Demonstrate various types of subqueries and their use cases

-- ============================================
-- 1. Scalar Subquery (Returns Single Value)
-- ============================================

-- Example: Employees earning more than company average
SELECT 
    employee_id,
    first_name,
    last_name,
    salary,
    (SELECT AVG(salary) FROM employees) AS company_avg_salary,
    salary - (SELECT AVG(salary) FROM employees) AS difference_from_avg
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees)
ORDER BY salary DESC;

-- Example: Orders above average order value
SELECT 
    order_id,
    customer_id,
    total_amount,
    (SELECT AVG(total_amount) FROM orders) AS avg_order_value
FROM orders
WHERE total_amount > (SELECT AVG(total_amount) FROM orders)
ORDER BY total_amount DESC;

-- ============================================
-- 2. Subquery in WHERE Clause
-- ============================================

-- Example: Employees in departments with more than 3 employees
SELECT 
    e.employee_id,
    e.first_name,
    e.last_name,
    d.department_name
FROM employees e
INNER JOIN departments d ON e.department_id = d.department_id
WHERE e.department_id IN (
    SELECT department_id
    FROM employees
    GROUP BY department_id
    HAVING COUNT(*) > 3
);

-- Example: Customers who have never placed an order
SELECT 
    customer_id,
    customer_name
FROM customers
WHERE customer_id NOT IN (
    SELECT DISTINCT customer_id 
    FROM orders 
    WHERE customer_id IS NOT NULL
);

-- ============================================
-- 3. Correlated Subquery
-- ============================================

-- Example: Employees earning more than their department average
SELECT 
    e1.employee_id,
    e1.first_name,
    e1.last_name,
    e1.salary,
    d.department_name,
    (SELECT AVG(e2.salary) 
     FROM employees e2 
     WHERE e2.department_id = e1.department_id) AS dept_avg_salary
FROM employees e1
INNER JOIN departments d ON e1.department_id = d.department_id
WHERE e1.salary > (
    SELECT AVG(e2.salary) 
    FROM employees e2 
    WHERE e2.department_id = e1.department_id
)
ORDER BY e1.department_id, e1.salary DESC;

-- Example: Products with price above category average
SELECT 
    p1.product_id,
    p1.product_name,
    p1.unit_price,
    (SELECT AVG(p2.unit_price) 
     FROM products p2 
     WHERE p2.category = p1.category) AS category_avg_price
FROM products p1
WHERE p1.unit_price > (
    SELECT AVG(p2.unit_price) 
    FROM products p2 
    WHERE p2.category = p1.category
);

-- ============================================
-- 4. EXISTS vs IN
-- ============================================

-- Using IN (works but can be slower with large datasets)
SELECT 
    c.customer_id,
    c.customer_name
FROM customers c
WHERE c.customer_id IN (
    SELECT DISTINCT customer_id 
    FROM orders
);

-- Using EXISTS (often faster, especially with large datasets)
SELECT 
    c.customer_id,
    c.customer_name
FROM customers c
WHERE EXISTS (
    SELECT 1 
    FROM orders o 
    WHERE o.customer_id = c.customer_id
);

-- EXISTS stops at first match (more efficient)
-- IN must check all values in the list

-- Example: Products that have been ordered
SELECT 
    p.product_id,
    p.product_name
FROM products p
WHERE EXISTS (
    SELECT 1 
    FROM order_items oi 
    WHERE oi.product_id = p.product_id
);

-- ============================================
-- 5. Subquery in FROM Clause (Derived Table)
-- ============================================

-- Example: Department statistics
SELECT 
    d.department_name,
    dept_stats.employee_count,
    dept_stats.avg_salary,
    dept_stats.total_payroll
FROM departments d
INNER JOIN (
    SELECT 
        department_id,
        COUNT(*) AS employee_count,
        AVG(salary) AS avg_salary,
        SUM(salary) AS total_payroll
    FROM employees
    GROUP BY department_id
) dept_stats ON d.department_id = dept_stats.department_id
ORDER BY dept_stats.avg_salary DESC;

-- Example: Monthly sales summary
SELECT 
    monthly_sales.order_month,
    monthly_sales.order_count,
    monthly_sales.total_revenue,
    monthly_sales.avg_order_value
FROM (
    SELECT 
        strftime('%Y-%m', order_date) AS order_month,
        COUNT(*) AS order_count,
        SUM(total_amount) AS total_revenue,
        AVG(total_amount) AS avg_order_value
    FROM orders
    GROUP BY strftime('%Y-%m', order_date)
) monthly_sales
WHERE monthly_sales.total_revenue > 1000
ORDER BY monthly_sales.order_month DESC;

-- ============================================
-- 6. Subquery in SELECT Clause
-- ============================================

-- Example: Employee with department info and order count
SELECT 
    e.employee_id,
    e.first_name,
    e.last_name,
    e.salary,
    (SELECT d.department_name 
     FROM departments d 
     WHERE d.department_id = e.department_id) AS department_name,
    (SELECT COUNT(*) 
     FROM orders o 
     WHERE o.employee_id = e.employee_id) AS order_count
FROM employees e
ORDER BY order_count DESC;

-- ============================================
-- 7. Multiple Subqueries
-- ============================================

-- Example: Customer with multiple statistics
SELECT 
    c.customer_id,
    c.customer_name,
    (SELECT COUNT(*) FROM orders o WHERE o.customer_id = c.customer_id) AS order_count,
    (SELECT SUM(total_amount) FROM orders o WHERE o.customer_id = c.customer_id) AS total_spent,
    (SELECT AVG(total_amount) FROM orders o WHERE o.customer_id = c.customer_id) AS avg_order_value,
    (SELECT MAX(order_date) FROM orders o WHERE o.customer_id = c.customer_id) AS last_order_date
FROM customers c
ORDER BY total_spent DESC;

-- ============================================
-- 8. Subquery vs JOIN Comparison
-- ============================================

-- Using Subquery (can be slower)
SELECT 
    e.employee_id,
    e.first_name,
    e.salary
FROM employees e
WHERE e.salary > (
    SELECT AVG(salary) 
    FROM employees e2 
    WHERE e2.department_id = e.department_id
);

-- Using JOIN (often faster, more readable)
SELECT 
    e1.employee_id,
    e1.first_name,
    e1.salary
FROM employees e1
INNER JOIN (
    SELECT department_id, AVG(salary) AS avg_salary
    FROM employees
    GROUP BY department_id
) dept_avg ON e1.department_id = dept_avg.department_id
WHERE e1.salary > dept_avg.avg_salary;

-- ============================================
-- 9. Nested Subqueries
-- ============================================

-- Example: Top customer by revenue in each department
SELECT 
    d.department_name,
    c.customer_name,
    customer_revenue.total_spent
FROM departments d
INNER JOIN employees e ON d.department_id = e.department_id
INNER JOIN orders o ON e.employee_id = o.employee_id
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN (
    SELECT 
        o2.customer_id,
        SUM(o2.total_amount) AS total_spent
    FROM orders o2
    GROUP BY o2.customer_id
) customer_revenue ON c.customer_id = customer_revenue.customer_id
WHERE customer_revenue.total_spent = (
    SELECT MAX(cust_rev.total_spent)
    FROM (
        SELECT 
            o3.customer_id,
            SUM(o3.total_amount) AS total_spent
        FROM orders o3
        INNER JOIN employees e3 ON o3.employee_id = e3.employee_id
        WHERE e3.department_id = d.department_id
        GROUP BY o3.customer_id
    ) cust_rev
)
ORDER BY d.department_name;

-- ============================================
-- 10. Common Table Expressions (CTEs) - Better Alternative
-- ============================================

-- CTEs are often better than nested subqueries for readability

-- Example: Using CTE instead of nested subquery
WITH dept_avg_salary AS (
    SELECT 
        department_id,
        AVG(salary) AS avg_salary
    FROM employees
    GROUP BY department_id
),
high_earners AS (
    SELECT 
        e.employee_id,
        e.first_name,
        e.salary,
        e.department_id,
        das.avg_salary
    FROM employees e
    INNER JOIN dept_avg_salary das ON e.department_id = das.department_id
    WHERE e.salary > das.avg_salary
)
SELECT 
    d.department_name,
    he.first_name,
    he.salary,
    he.avg_salary,
    (he.salary - he.avg_salary) AS difference
FROM high_earners he
INNER JOIN departments d ON he.department_id = d.department_id
ORDER BY d.department_name, he.salary DESC;

-- ============================================
-- 11. Subquery Best Practices
-- ============================================

-- ✅ DO: Use EXISTS instead of IN when checking existence
SELECT * FROM customers c
WHERE EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.customer_id);

-- ✅ DO: Use JOINs when possible (usually faster than subqueries)
-- Instead of correlated subquery, consider JOIN

-- ✅ DO: Use CTEs for complex nested subqueries (better readability)

-- ❌ DON'T: Use subqueries when a simple JOIN would work
-- BAD:
-- SELECT * FROM employees e
-- WHERE e.department_id IN (SELECT department_id FROM departments WHERE ...)

-- GOOD:
-- SELECT e.* FROM employees e
-- INNER JOIN departments d ON e.department_id = d.department_id
-- WHERE d....

-- ============================================
-- 12. ALL, ANY, SOME Operators
-- ============================================

-- Example: Employees earning more than ALL employees in IT
SELECT 
    e.employee_id,
    e.first_name,
    e.salary
FROM employees e
WHERE e.salary > ALL (
    SELECT salary 
    FROM employees e2
    INNER JOIN departments d ON e2.department_id = d.department_id
    WHERE d.department_name = 'IT'
);

-- Equivalent using MAX
SELECT 
    e.employee_id,
    e.first_name,
    e.salary
FROM employees e
WHERE e.salary > (
    SELECT MAX(salary) 
    FROM employees e2
    INNER JOIN departments d ON e2.department_id = d.department_id
    WHERE d.department_name = 'IT'
);

-- Example: Employees earning more than ANY employee in Sales
SELECT 
    e.employee_id,
    e.first_name,
    e.salary
FROM employees e
WHERE e.salary > ANY (
    SELECT salary 
    FROM employees e2
    INNER JOIN departments d ON e2.department_id = d.department_id
    WHERE d.department_name = 'Sales'
);

-- Equivalent using MIN
SELECT 
    e.employee_id,
    e.first_name,
    e.salary
FROM employees e
WHERE e.salary > (
    SELECT MIN(salary) 
    FROM employees e2
    INNER JOIN departments d ON e2.department_id = d.department_id
    WHERE d.department_name = 'Sales'
);

-- ============================================
-- 13. Practice Exercises
-- ============================================

-- Exercise 1: Find the second highest salary using subquery
-- Exercise 2: List products that have never been ordered
-- Exercise 3: Find customers who have ordered all products in a category
-- Exercise 4: Get employees who have processed more orders than the company average

