-- ============================================
-- VIEWS - Examples and Best Practices
-- ============================================

-- Database: practice_database.db
-- Purpose: Demonstrate creating and using views

-- Note: SQLite supports views but has limited support for materialized views
-- Some examples show SQL Server syntax for reference

-- ============================================
-- 1. Simple View
-- ============================================

-- Create a view for active employees
CREATE VIEW vw_active_employees AS
SELECT 
    e.employee_id,
    e.first_name,
    e.last_name,
    e.email,
    e.salary,
    e.hire_date,
    d.department_name
FROM employees e
INNER JOIN departments d ON e.department_id = d.department_id
WHERE e.is_active = 1;

-- Use the view
SELECT * FROM vw_active_employees
WHERE salary > 50000
ORDER BY salary DESC;

-- ============================================
-- 2. Complex View with Joins
-- ============================================

-- Create a view for order details
CREATE VIEW vw_order_details AS
SELECT 
    o.order_id,
    o.order_date,
    c.customer_name,
    c.email AS customer_email,
    e.first_name || ' ' || e.last_name AS sales_rep_name,
    p.product_name,
    oi.quantity,
    oi.unit_price,
    (oi.quantity * oi.unit_price) AS line_total,
    o.total_amount AS order_total
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
LEFT JOIN employees e ON o.employee_id = e.employee_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p ON oi.product_id = p.product_id;

-- Use the view
SELECT 
    customer_name,
    COUNT(DISTINCT order_id) AS order_count,
    SUM(line_total) AS total_spent
FROM vw_order_details
GROUP BY customer_name
ORDER BY total_spent DESC;

-- ============================================
-- 3. View with Aggregations
-- ============================================

-- Create a view for department statistics
CREATE VIEW vw_department_stats AS
SELECT 
    d.department_id,
    d.department_name,
    COUNT(e.employee_id) AS employee_count,
    AVG(e.salary) AS avg_salary,
    MIN(e.salary) AS min_salary,
    MAX(e.salary) AS max_salary,
    SUM(e.salary) AS total_payroll
FROM departments d
LEFT JOIN employees e ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name;

-- Use the view
SELECT * FROM vw_department_stats
WHERE employee_count > 3
ORDER BY avg_salary DESC;

-- ============================================
-- 4. View for Security (Hiding Sensitive Data)
-- ============================================

-- Create a view that hides salary information
CREATE VIEW vw_employee_public AS
SELECT 
    employee_id,
    first_name,
    last_name,
    email,
    hire_date,
    department_id
FROM employees;

-- Regular users can query this view without seeing salaries
SELECT * FROM vw_employee_public
WHERE department_id = 1;

-- ============================================
-- 5. View with Calculated Columns
-- ============================================

-- Create a view with calculated fields
CREATE VIEW vw_customer_summary AS
SELECT 
    c.customer_id,
    c.customer_name,
    c.email,
    COUNT(o.order_id) AS total_orders,
    COALESCE(SUM(o.total_amount), 0) AS total_spent,
    COALESCE(AVG(o.total_amount), 0) AS avg_order_value,
    MIN(o.order_date) AS first_order_date,
    MAX(o.order_date) AS last_order_date,
    CASE 
        WHEN COALESCE(SUM(o.total_amount), 0) > 1000 THEN 'VIP'
        WHEN COALESCE(SUM(o.total_amount), 0) > 500 THEN 'Regular'
        ELSE 'New'
    END AS customer_tier
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name, c.email;

-- Use the view
SELECT * FROM vw_customer_summary
WHERE customer_tier = 'VIP'
ORDER BY total_spent DESC;

-- ============================================
-- 6. Updatable View (Simple Views)
-- ============================================

-- Simple views based on single table can be updated
CREATE VIEW vw_products_simple AS
SELECT 
    product_id,
    product_name,
    unit_price,
    category
FROM products
WHERE is_active = 1;

-- You can INSERT, UPDATE, DELETE on simple views
-- UPDATE vw_products_simple 
-- SET unit_price = 99.99 
-- WHERE product_id = 1;

-- ============================================
-- 7. View with WHERE Clause
-- ============================================

-- Create a view for recent orders
CREATE VIEW vw_recent_orders AS
SELECT 
    o.order_id,
    o.order_date,
    c.customer_name,
    o.total_amount,
    e.first_name || ' ' || e.last_name AS sales_rep
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
LEFT JOIN employees e ON o.employee_id = e.employee_id
WHERE o.order_date >= date('now', '-3 months');

-- Use the view
SELECT * FROM vw_recent_orders
ORDER BY order_date DESC;

-- ============================================
-- 8. Nested Views (Views Based on Views)
-- ============================================

-- Create a view based on another view
CREATE VIEW vw_high_value_customers AS
SELECT 
    customer_id,
    customer_name,
    total_spent,
    customer_tier
FROM vw_customer_summary
WHERE customer_tier = 'VIP'
ORDER BY total_spent DESC;

-- Use nested view
SELECT * FROM vw_high_value_customers;

-- ============================================
-- 9. View with Window Functions
-- ============================================

-- Create a view with ranking
CREATE VIEW vw_employee_rankings AS
SELECT 
    e.employee_id,
    e.first_name,
    e.last_name,
    e.salary,
    d.department_name,
    RANK() OVER (PARTITION BY d.department_id ORDER BY e.salary DESC) AS salary_rank_in_dept,
    RANK() OVER (ORDER BY e.salary DESC) AS salary_rank_overall
FROM employees e
INNER JOIN departments d ON e.department_id = d.department_id;

-- Use the view
SELECT * FROM vw_employee_rankings
WHERE salary_rank_in_dept <= 3
ORDER BY department_name, salary_rank_in_dept;

-- ============================================
-- 10. Dropping and Altering Views
-- ============================================

-- Drop a view
-- DROP VIEW IF EXISTS vw_old_view;

-- Note: SQLite doesn't support ALTER VIEW
-- You must DROP and recreate

-- ============================================
-- 11. View Best Practices
-- ============================================

-- ✅ DO: Use views to simplify complex queries
-- ✅ DO: Use views for security (hide sensitive columns)
-- ✅ DO: Document view purpose and dependencies
-- ✅ DO: Use meaningful view names (prefix with vw_)

-- ❌ DON'T: Nest views too deeply (performance impact)
-- ❌ DON'T: Create views that are rarely used
-- ❌ DON'T: Use views when a simple query would suffice

-- ============================================
-- 12. Materialized Views (SQL Server Example)
-- ============================================

-- Note: SQLite doesn't support materialized views
-- This is SQL Server syntax for reference:

/*
CREATE MATERIALIZED VIEW vw_monthly_sales_materialized AS
SELECT 
    YEAR(order_date) AS order_year,
    MONTH(order_date) AS order_month,
    SUM(total_amount) AS monthly_revenue,
    COUNT(*) AS order_count
FROM orders
GROUP BY YEAR(order_date), MONTH(order_date);

-- Materialized views store data physically and need to be refreshed
REFRESH MATERIALIZED VIEW vw_monthly_sales_materialized;
*/

-- SQLite alternative: Create a table and refresh it periodically
CREATE TABLE IF NOT EXISTS monthly_sales_cache AS
SELECT 
    strftime('%Y-%m', order_date) AS order_month,
    SUM(total_amount) AS monthly_revenue,
    COUNT(*) AS order_count
FROM orders
GROUP BY strftime('%Y-%m', order_date);

-- ============================================
-- 13. View for Reporting
-- ============================================

-- Create a comprehensive reporting view
CREATE VIEW vw_sales_report AS
SELECT 
    strftime('%Y-%m', o.order_date) AS order_month,
    d.department_name,
    c.customer_name,
    p.product_name,
    SUM(oi.quantity) AS total_quantity,
    SUM(oi.quantity * oi.unit_price) AS total_revenue,
    COUNT(DISTINCT o.order_id) AS order_count
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN employees e ON o.employee_id = e.employee_id
INNER JOIN departments d ON e.department_id = d.department_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p ON oi.product_id = p.product_id
GROUP BY 
    strftime('%Y-%m', o.order_date),
    d.department_name,
    c.customer_name,
    p.product_name;

-- Use for reporting
SELECT 
    order_month,
    department_name,
    SUM(total_revenue) AS dept_monthly_revenue
FROM vw_sales_report
GROUP BY order_month, department_name
ORDER BY order_month DESC, dept_monthly_revenue DESC;

-- ============================================
-- 14. Practice Exercises
-- ============================================

-- Exercise 1: Create a view for products with their total sales
-- Exercise 2: Create a view for employees with their order statistics
-- Exercise 3: Create a view that shows monthly department performance
-- Exercise 4: Create a view for customer lifetime value calculation

