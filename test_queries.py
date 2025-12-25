#!/usr/bin/env python3
"""Test that example queries work with practice_database.db"""

import sqlite3
import sys

def test_query(conn, query_name, query):
    """Test a single query"""
    try:
        cursor = conn.cursor()
        cursor.execute(query)
        results = cursor.fetchall()
        print(f"✅ {query_name}: SUCCESS ({len(results)} rows)")
        return True
    except Exception as e:
        print(f"❌ {query_name}: FAILED - {str(e)}")
        return False

def main():
    conn = sqlite3.connect('practice_database.db')
    print("Testing example queries against practice_database.db...\n")
    
    tests_passed = 0
    tests_failed = 0
    
    # Test 1: Basic JOIN
    query1 = """
    SELECT 
        e.employee_id,
        e.first_name,
        e.last_name,
        e.salary,
        d.department_name
    FROM employees e
    INNER JOIN departments d ON e.department_id = d.department_id
    LIMIT 5;
    """
    if test_query(conn, "Basic INNER JOIN", query1):
        tests_passed += 1
    else:
        tests_failed += 1
    
    # Test 2: GROUP BY
    query2 = """
    SELECT 
        d.department_name,
        COUNT(e.employee_id) AS employee_count,
        AVG(e.salary) AS avg_salary
    FROM departments d
    LEFT JOIN employees e ON d.department_id = e.department_id
    GROUP BY d.department_id, d.department_name;
    """
    if test_query(conn, "GROUP BY with aggregation", query2):
        tests_passed += 1
    else:
        tests_failed += 1
    
    # Test 3: Window Function
    query3 = """
    SELECT 
        employee_id,
        first_name,
        salary,
        ROW_NUMBER() OVER (ORDER BY salary DESC) AS salary_rank
    FROM employees
    LIMIT 5;
    """
    if test_query(conn, "Window Function ROW_NUMBER", query3):
        tests_passed += 1
    else:
        tests_failed += 1
    
    # Test 4: Subquery
    query4 = """
    SELECT 
        employee_id,
        first_name,
        salary
    FROM employees
    WHERE salary > (SELECT AVG(salary) FROM employees)
    LIMIT 5;
    """
    if test_query(conn, "Subquery in WHERE", query4):
        tests_passed += 1
    else:
        tests_failed += 1
    
    # Test 5: Complex JOIN with multiple tables
    query5 = """
    SELECT 
        o.order_id,
        o.order_date,
        c.customer_name,
        p.product_name,
        oi.quantity,
        oi.unit_price
    FROM orders o
    INNER JOIN customers c ON o.customer_id = c.customer_id
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    INNER JOIN products p ON oi.product_id = p.product_id
    LIMIT 5;
    """
    if test_query(conn, "Multiple table JOIN", query5):
        tests_passed += 1
    else:
        tests_failed += 1
    
    # Test 6: LAG window function
    query6 = """
    SELECT 
        order_id,
        order_date,
        total_amount,
        LAG(total_amount) OVER (ORDER BY order_date) AS previous_order_amount
    FROM orders
    LIMIT 5;
    """
    if test_query(conn, "Window Function LAG", query6):
        tests_passed += 1
    else:
        tests_failed += 1
    
    # Test 7: CTE
    query7 = """
    WITH high_salary_employees AS (
        SELECT employee_id, first_name, salary
        FROM employees
        WHERE salary > 50000
    )
    SELECT * FROM high_salary_employees
    LIMIT 5;
    """
    if test_query(conn, "Common Table Expression (CTE)", query7):
        tests_passed += 1
    else:
        tests_failed += 1
    
    # Test 8: Finding gaps
    query8 = """
    WITH order_gaps AS (
        SELECT 
            order_id,
            LAG(order_id) OVER (ORDER BY order_id) AS prev_order_id
        FROM orders
    )
    SELECT 
        prev_order_id + 1 AS gap_start,
        order_id - 1 AS gap_end
    FROM order_gaps
    WHERE order_id - prev_order_id > 1
    LIMIT 5;
    """
    if test_query(conn, "Finding gaps in sequence", query8):
        tests_passed += 1
    else:
        tests_failed += 1
    
    conn.close()
    
    print(f"\n{'='*50}")
    print(f"Tests Passed: {tests_passed}")
    print(f"Tests Failed: {tests_failed}")
    print(f"{'='*50}")
    
    if tests_failed == 0:
        print("\n✅ All queries are compatible with practice_database.db!")
        return 0
    else:
        print("\n❌ Some queries failed. Check the errors above.")
        return 1

if __name__ == "__main__":
    sys.exit(main())

