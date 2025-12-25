-- ============================================
-- FUNCTIONS - Examples and Best Practices
-- ============================================

-- Database: practice_database.db
-- Purpose: Demonstrate SQL functions, especially window functions

-- ============================================
-- 1. Window Functions - ROW_NUMBER()
-- ============================================

-- Assign sequential numbers to rows
SELECT 
    employee_id,
    first_name,
    last_name,
    salary,
    department_id,
    ROW_NUMBER() OVER (ORDER BY salary DESC) AS salary_rank
FROM employees;

-- Row number partitioned by department
SELECT 
    employee_id,
    first_name,
    salary,
    department_id,
    ROW_NUMBER() OVER (PARTITION BY department_id ORDER BY salary DESC) AS dept_salary_rank
FROM employees
ORDER BY department_id, salary DESC;

-- ============================================
-- 2. Window Functions - RANK() and DENSE_RANK()
-- ============================================

-- RANK: Leaves gaps when there are ties
SELECT 
    employee_id,
    first_name,
    salary,
    RANK() OVER (ORDER BY salary DESC) AS rank_with_gaps,
    DENSE_RANK() OVER (ORDER BY salary DESC) AS rank_no_gaps
FROM employees;

-- Rank within department
SELECT 
    employee_id,
    first_name,
    salary,
    department_id,
    RANK() OVER (PARTITION BY department_id ORDER BY salary DESC) AS dept_rank
FROM employees
ORDER BY department_id, dept_rank;

-- ============================================
-- 3. Window Functions - LAG() and LEAD()
-- ============================================

-- Compare current row with previous/next row
SELECT 
    order_id,
    order_date,
    total_amount,
    LAG(total_amount) OVER (ORDER BY order_date) AS previous_order_amount,
    LEAD(total_amount) OVER (ORDER BY order_date) AS next_order_amount,
    total_amount - LAG(total_amount) OVER (ORDER BY order_date) AS difference_from_previous
FROM orders
ORDER BY order_date;

-- Compare with previous order by same customer
SELECT 
    customer_id,
    order_id,
    order_date,
    total_amount,
    LAG(total_amount) OVER (PARTITION BY customer_id ORDER BY order_date) AS prev_customer_order
FROM orders
ORDER BY customer_id, order_date;

-- ============================================
-- 4. Window Functions - Aggregate Functions
-- ============================================

-- Running total
SELECT 
    order_id,
    order_date,
    total_amount,
    SUM(total_amount) OVER (ORDER BY order_date) AS running_total
FROM orders
ORDER BY order_date;

-- Running total by customer
SELECT 
    customer_id,
    order_id,
    order_date,
    total_amount,
    SUM(total_amount) OVER (PARTITION BY customer_id ORDER BY order_date) AS customer_running_total
FROM orders
ORDER BY customer_id, order_date;

-- Moving average (last 3 orders)
SELECT 
    order_id,
    order_date,
    total_amount,
    AVG(total_amount) OVER (
        ORDER BY order_date 
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS moving_avg_3_orders
FROM orders
ORDER BY order_date;

-- ============================================
-- 5. Window Functions - FIRST_VALUE() and LAST_VALUE()
-- ============================================

-- Get first and last values in window
SELECT 
    customer_id,
    order_id,
    order_date,
    total_amount,
    FIRST_VALUE(total_amount) OVER (
        PARTITION BY customer_id 
        ORDER BY order_date
    ) AS first_order_amount,
    LAST_VALUE(total_amount) OVER (
        PARTITION BY customer_id 
        ORDER BY order_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS last_order_amount
FROM orders
ORDER BY customer_id, order_date;

-- ============================================
-- 6. Window Functions - NTILE()
-- ============================================

-- Divide rows into buckets (e.g., quartiles, deciles)
SELECT 
    employee_id,
    first_name,
    salary,
    NTILE(4) OVER (ORDER BY salary DESC) AS salary_quartile
FROM employees;

-- Quartiles by department
SELECT 
    employee_id,
    first_name,
    salary,
    department_id,
    NTILE(4) OVER (PARTITION BY department_id ORDER BY salary DESC) AS dept_quartile
FROM employees
ORDER BY department_id, salary DESC;

-- ============================================
-- 7. Window Functions - PERCENT_RANK() and CUME_DIST()
-- ============================================

-- Percent rank: relative rank as percentage
SELECT 
    employee_id,
    first_name,
    salary,
    PERCENT_RANK() OVER (ORDER BY salary) AS percent_rank,
    CUME_DIST() OVER (ORDER BY salary) AS cumulative_distribution
FROM employees;

-- ============================================
-- 8. Scalar Functions - String Functions
-- ============================================

-- Concatenation
SELECT 
    first_name || ' ' || last_name AS full_name,
    UPPER(first_name) AS first_name_upper,
    LOWER(email) AS email_lower,
    LENGTH(first_name) AS name_length,
    SUBSTR(email, 1, INSTR(email, '@') - 1) AS email_username
FROM employees;

-- ============================================
-- 9. Scalar Functions - Date Functions
-- ============================================

-- SQLite date functions
SELECT 
    order_id,
    order_date,
    date(order_date, '+1 month') AS next_month,
    date(order_date, '-1 year') AS last_year,
    strftime('%Y', order_date) AS order_year,
    strftime('%m', order_date) AS order_month,
    strftime('%d', order_date) AS order_day,
    julianday('now') - julianday(order_date) AS days_ago
FROM orders;

-- ============================================
-- 10. Scalar Functions - Numeric Functions
-- ============================================

SELECT 
    product_id,
    product_name,
    unit_price,
    ROUND(unit_price, 2) AS rounded_price,
    CEIL(unit_price) AS ceiling_price,
    FLOOR(unit_price) AS floor_price,
    ABS(unit_price - 50) AS diff_from_50
FROM products;

-- ============================================
-- 11. Aggregate Functions with Window
-- ============================================

-- Compare individual values to group statistics
SELECT 
    employee_id,
    first_name,
    salary,
    department_id,
    AVG(salary) OVER (PARTITION BY department_id) AS dept_avg_salary,
    salary - AVG(salary) OVER (PARTITION BY department_id) AS diff_from_dept_avg,
    MAX(salary) OVER (PARTITION BY department_id) AS dept_max_salary,
    MIN(salary) OVER (PARTITION BY department_id) AS dept_min_salary
FROM employees
ORDER BY department_id, salary DESC;

-- ============================================
-- 12. Window Frame Specifications
-- ============================================

-- ROWS: Physical rows
SELECT 
    order_date,
    total_amount,
    SUM(total_amount) OVER (
        ORDER BY order_date 
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS sum_last_3_orders
FROM orders
ORDER BY order_date;

-- RANGE: Logical range of values
SELECT 
    order_date,
    total_amount,
    SUM(total_amount) OVER (
        ORDER BY order_date 
        RANGE BETWEEN INTERVAL '7 days' PRECEDING AND CURRENT ROW
    ) AS sum_last_7_days
FROM orders
ORDER BY order_date;

-- ============================================
-- 13. Common Use Cases for Window Functions
-- ============================================

-- Top N per group (alternative to correlated subquery)
WITH ranked_employees AS (
    SELECT 
        employee_id,
        first_name,
        salary,
        department_id,
        ROW_NUMBER() OVER (PARTITION BY department_id ORDER BY salary DESC) AS rn
    FROM employees
)
SELECT * FROM ranked_employees
WHERE rn <= 3
ORDER BY department_id, rn;

-- Calculate percentage of total
SELECT 
    customer_id,
    order_id,
    total_amount,
    total_amount * 100.0 / SUM(total_amount) OVER () AS percent_of_total
FROM orders
ORDER BY total_amount DESC;

-- Find gaps in sequence (using LAG)
WITH order_sequence AS (
    SELECT 
        order_id,
        LAG(order_id) OVER (ORDER BY order_id) AS prev_order_id
    FROM orders
)
SELECT 
    prev_order_id + 1 AS gap_start,
    order_id - 1 AS gap_end
FROM order_sequence
WHERE order_id - prev_order_id > 1;

-- ============================================
-- 14. User-Defined Functions (SQLite)
-- ============================================

-- SQLite supports user-defined functions via programming languages
-- Example in Python (sqlite3 module):
/*
import sqlite3

def calculate_discount(price, discount_percent):
    return price * (1 - discount_percent / 100)

conn = sqlite3.connect('practice_database.db')
conn.create_function('calculate_discount', 2, calculate_discount)

# Then use in SQL:
# SELECT product_name, unit_price, 
#        calculate_discount(unit_price, 10) AS discounted_price
# FROM products;
*/

-- ============================================
-- 15. Function Best Practices
-- ============================================

-- ✅ DO: Use window functions instead of self-joins when possible
-- ✅ DO: Understand OVER() clause thoroughly
-- ✅ DO: Use appropriate window frame (ROWS vs RANGE)
-- ✅ DO: Consider performance implications of window functions

-- ❌ DON'T: Use functions in WHERE clause on indexed columns
-- ❌ DON'T: Overuse window functions when simple aggregation works
-- ❌ DON'T: Forget to specify ORDER BY in OVER() when needed

-- ============================================
-- 16. Practice Exercises
-- ============================================

-- Exercise 1: Find the second highest salary in each department
-- Exercise 2: Calculate month-over-month growth in sales
-- Exercise 3: Find customers whose order value is increasing
-- Exercise 4: Get running totals and running averages for sales

