#!/usr/bin/env python3
"""Verify that database schema matches what SQL scripts expect"""

import sqlite3
import re
import os

def get_expected_tables():
    """Tables expected by SQL scripts"""
    return {
        'departments': ['department_id', 'department_name', 'location', 'budget', 'created_date'],
        'employees': ['employee_id', 'first_name', 'last_name', 'email', 'salary', 'department_id', 'manager_id', 'hire_date', 'is_active'],
        'customers': ['customer_id', 'customer_name', 'email', 'phone', 'address', 'city', 'country', 'created_date'],
        'products': ['product_id', 'product_name', 'category', 'unit_price', 'stock_quantity', 'is_active', 'description'],
        'orders': ['order_id', 'customer_id', 'employee_id', 'order_date', 'total_amount', 'status'],
        'order_items': ['order_item_id', 'order_id', 'product_id', 'quantity', 'unit_price'],
        'sales': ['sale_id', 'employee_id', 'product_id', 'sale_date', 'quantity', 'unit_price', 'total_amount'],
        'sequences': ['sequence_id', 'sequence_value', 'created_date']
    }

def get_actual_schema(conn):
    """Get actual database schema"""
    cursor = conn.cursor()
    cursor.execute("SELECT name FROM sqlite_master WHERE type='table' ORDER BY name")
    tables = [row[0] for row in cursor.fetchall()]
    
    schema = {}
    for table in tables:
        cursor.execute(f"PRAGMA table_info({table})")
        columns = [(row[1], row[2]) for row in cursor.fetchall()]  # (name, type)
        schema[table] = columns
    
    return schema

def verify_schema():
    """Verify database schema matches expected"""
    print("=" * 60)
    print("VERIFYING DATABASE SCHEMA SYNC")
    print("=" * 60)
    
    if not os.path.exists('practice_database.db'):
        print("❌ ERROR: practice_database.db not found!")
        return False
    
    conn = sqlite3.connect('practice_database.db')
    expected = get_expected_tables()
    actual = get_actual_schema(conn)
    
    all_good = True
    
    # Check all expected tables exist
    print("\n1. Checking tables exist...")
    for table in expected:
        if table in actual:
            print(f"   ✅ {table} - EXISTS")
        else:
            print(f"   ❌ {table} - MISSING")
            all_good = False
    
    # Check columns match
    print("\n2. Checking columns match...")
    for table, expected_cols in expected.items():
        if table not in actual:
            continue
        
        actual_cols = [col[0] for col in actual[table]]
        missing = set(expected_cols) - set(actual_cols)
        extra = set(actual_cols) - set(expected_cols)
        
        if not missing and not extra:
            print(f"   ✅ {table} - All columns match ({len(actual_cols)} columns)")
        else:
            if missing:
                print(f"   ❌ {table} - Missing columns: {missing}")
                all_good = False
            if extra:
                print(f"   ⚠️  {table} - Extra columns: {extra} (OK, but not used in examples)")
    
    # Check relationships
    print("\n3. Checking foreign key relationships...")
    cursor = conn.cursor()
    cursor.execute("""
        SELECT 
            m.name AS table_name,
            p."from" AS column_name,
            p."table" AS referenced_table,
            p."to" AS referenced_column
        FROM sqlite_master m
        JOIN pragma_foreign_key_list(m.name) p
        ORDER BY m.name, p.id
    """)
    
    fks = cursor.fetchall()
    expected_fks = [
        ('employees', 'department_id', 'departments', 'department_id'),
        ('employees', 'manager_id', 'employees', 'employee_id'),
        ('orders', 'customer_id', 'customers', 'customer_id'),
        ('orders', 'employee_id', 'employees', 'employee_id'),
        ('order_items', 'order_id', 'orders', 'order_id'),
        ('order_items', 'product_id', 'products', 'product_id'),
        ('sales', 'employee_id', 'employees', 'employee_id'),
        ('sales', 'product_id', 'products', 'product_id'),
    ]
    
    found_fks = [(fk[0], fk[1], fk[2], fk[3]) for fk in fks]
    for expected_fk in expected_fks:
        if expected_fk in found_fks:
            print(f"   ✅ {expected_fk[0]}.{expected_fk[1]} → {expected_fk[2]}.{expected_fk[3]}")
        else:
            print(f"   ⚠️  {expected_fk[0]}.{expected_fk[1]} → {expected_fk[2]}.{expected_fk[3]} (may not be enforced)")
    
    # Check data exists
    print("\n4. Checking data exists...")
    for table in expected:
        cursor.execute(f"SELECT COUNT(*) FROM {table}")
        count = cursor.fetchone()[0]
        if count > 0:
            print(f"   ✅ {table} - {count} rows")
        else:
            print(f"   ⚠️  {table} - 0 rows (empty table)")
    
    # Test a sample query from scripts
    print("\n5. Testing sample queries from SQL files...")
    test_queries = [
        ("JOIN Example", """
            SELECT e.employee_id, e.first_name, d.department_name
            FROM employees e
            INNER JOIN departments d ON e.department_id = d.department_id
            LIMIT 1
        """),
        ("GROUP BY Example", """
            SELECT d.department_name, COUNT(e.employee_id) AS emp_count
            FROM departments d
            LEFT JOIN employees e ON d.department_id = e.department_id
            GROUP BY d.department_id, d.department_name
            LIMIT 1
        """),
        ("Window Function Example", """
            SELECT employee_id, salary,
                   ROW_NUMBER() OVER (ORDER BY salary DESC) AS rank
            FROM employees
            LIMIT 1
        """),
    ]
    
    for name, query in test_queries:
        try:
            cursor.execute(query)
            cursor.fetchone()
            print(f"   ✅ {name} - Works")
        except Exception as e:
            print(f"   ❌ {name} - Failed: {str(e)}")
            all_good = False
    
    conn.close()
    
    print("\n" + "=" * 60)
    if all_good:
        print("✅ DATABASE IS FULLY SYNCED WITH SQL SCRIPTS!")
        print("=" * 60)
        return True
    else:
        print("❌ SOME ISSUES FOUND - Check above")
        print("=" * 60)
        return False

if __name__ == "__main__":
    verify_schema()

