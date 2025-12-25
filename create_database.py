#!/usr/bin/env python3
"""
SQL Practice Database Creator
Creates a SQLite database with sample data for SQL practice
"""

import sqlite3
import random
from datetime import datetime, timedelta

# Database file name
DB_FILE = 'practice_database.db'

def create_database():
    """Create the database schema and populate with sample data"""
    
    # Connect to database (creates if doesn't exist)
    conn = sqlite3.connect(DB_FILE)
    cursor = conn.cursor()
    
    print("Creating database schema...")
    
    # Drop tables if they exist (for clean recreation)
    tables = ['order_items', 'orders', 'sales', 'sequences', 'products', 
              'customers', 'employees', 'departments']
    for table in tables:
        cursor.execute(f"DROP TABLE IF EXISTS {table}")
    
    # Create Departments table
    cursor.execute("""
        CREATE TABLE departments (
            department_id INTEGER PRIMARY KEY AUTOINCREMENT,
            department_name TEXT NOT NULL,
            location TEXT,
            budget DECIMAL(10,2),
            created_date DATE DEFAULT CURRENT_DATE
        )
    """)
    
    # Create Employees table
    cursor.execute("""
        CREATE TABLE employees (
            employee_id INTEGER PRIMARY KEY AUTOINCREMENT,
            first_name TEXT NOT NULL,
            last_name TEXT NOT NULL,
            email TEXT UNIQUE,
            salary DECIMAL(10,2),
            department_id INTEGER,
            manager_id INTEGER,
            hire_date DATE,
            is_active INTEGER DEFAULT 1,
            FOREIGN KEY (department_id) REFERENCES departments(department_id),
            FOREIGN KEY (manager_id) REFERENCES employees(employee_id)
        )
    """)
    
    # Create Customers table
    cursor.execute("""
        CREATE TABLE customers (
            customer_id INTEGER PRIMARY KEY AUTOINCREMENT,
            customer_name TEXT NOT NULL,
            email TEXT,
            phone TEXT,
            address TEXT,
            city TEXT,
            country TEXT,
            created_date DATE DEFAULT CURRENT_DATE
        )
    """)
    
    # Create Products table
    cursor.execute("""
        CREATE TABLE products (
            product_id INTEGER PRIMARY KEY AUTOINCREMENT,
            product_name TEXT NOT NULL,
            category TEXT,
            unit_price DECIMAL(10,2),
            stock_quantity INTEGER,
            is_active INTEGER DEFAULT 1,
            description TEXT
        )
    """)
    
    # Create Orders table
    cursor.execute("""
        CREATE TABLE orders (
            order_id INTEGER PRIMARY KEY AUTOINCREMENT,
            customer_id INTEGER,
            employee_id INTEGER,
            order_date DATE,
            total_amount DECIMAL(10,2),
            status TEXT DEFAULT 'Completed',
            FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
            FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
        )
    """)
    
    # Create Order Items table
    cursor.execute("""
        CREATE TABLE order_items (
            order_item_id INTEGER PRIMARY KEY AUTOINCREMENT,
            order_id INTEGER,
            product_id INTEGER,
            quantity INTEGER,
            unit_price DECIMAL(10,2),
            FOREIGN KEY (order_id) REFERENCES orders(order_id),
            FOREIGN KEY (product_id) REFERENCES products(product_id)
        )
    """)
    
    # Create Sales table (for additional practice)
    cursor.execute("""
        CREATE TABLE sales (
            sale_id INTEGER PRIMARY KEY AUTOINCREMENT,
            employee_id INTEGER,
            product_id INTEGER,
            sale_date DATE,
            quantity INTEGER,
            unit_price DECIMAL(10,2),
            total_amount DECIMAL(10,2),
            FOREIGN KEY (employee_id) REFERENCES employees(employee_id),
            FOREIGN KEY (product_id) REFERENCES products(product_id)
        )
    """)
    
    # Create Sequences table (for gap-finding exercises)
    cursor.execute("""
        CREATE TABLE sequences (
            sequence_id INTEGER PRIMARY KEY,
            sequence_value TEXT,
            created_date DATE
        )
    """)
    
    print("Inserting sample data...")
    
    # Insert Departments
    departments_data = [
        ('Sales', 'New York', 500000),
        ('IT', 'San Francisco', 800000),
        ('HR', 'Chicago', 300000),
        ('Finance', 'Boston', 400000),
        ('Marketing', 'Los Angeles', 350000),
        ('Operations', 'Seattle', 450000),
    ]
    cursor.executemany("""
        INSERT INTO departments (department_name, location, budget)
        VALUES (?, ?, ?)
    """, departments_data)
    
    # Insert Employees
    first_names = ['John', 'Jane', 'Michael', 'Sarah', 'David', 'Emily', 
                   'Robert', 'Jessica', 'William', 'Ashley', 'James', 'Amanda',
                   'Richard', 'Melissa', 'Joseph', 'Deborah', 'Thomas', 'Lisa',
                   'Charles', 'Nancy', 'Christopher', 'Karen', 'Daniel', 'Betty']
    last_names = ['Smith', 'Johnson', 'Williams', 'Brown', 'Jones', 'Garcia',
                  'Miller', 'Davis', 'Rodriguez', 'Martinez', 'Hernandez', 'Lopez',
                  'Wilson', 'Anderson', 'Thomas', 'Taylor', 'Moore', 'Jackson',
                  'Martin', 'Lee', 'Thompson', 'White', 'Harris', 'Clark']
    
    employees_data = []
    dept_ids = list(range(1, 7))
    
    # Create managers first
    managers = []
    for i in range(6):
        first = random.choice(first_names)
        last = random.choice(last_names)
        email = f"{first.lower()}.{last.lower()}@company.com"
        salary = random.randint(80000, 120000)
        dept_id = dept_ids[i]
        hire_date = (datetime.now() - timedelta(days=random.randint(365, 1825))).date()
        
        cursor.execute("""
            INSERT INTO employees (first_name, last_name, email, salary, department_id, hire_date)
            VALUES (?, ?, ?, ?, ?, ?)
        """, (first, last, email, salary, dept_id, hire_date))
        manager_id = cursor.lastrowid
        managers.append(manager_id)
    
    # Create regular employees
    for i in range(50):
        first = random.choice(first_names)
        last = random.choice(last_names)
        email = f"{first.lower()}.{last.lower()}{i}@company.com"
        salary = random.randint(30000, 90000)
        dept_id = random.choice(dept_ids)
        manager_id = random.choice(managers) if random.random() > 0.3 else None
        hire_date = (datetime.now() - timedelta(days=random.randint(30, 1095))).date()
        
        employees_data.append((first, last, email, salary, dept_id, manager_id, hire_date))
    
    cursor.executemany("""
        INSERT INTO employees (first_name, last_name, email, salary, department_id, manager_id, hire_date)
        VALUES (?, ?, ?, ?, ?, ?, ?)
    """, employees_data)
    
    # Insert Customers
    customer_names = ['Acme Corp', 'Tech Solutions', 'Global Industries', 'Best Buy Co',
                     'Premium Services', 'Elite Products', 'Super Store', 'Mega Corp',
                     'Prime Suppliers', 'Top Traders', 'First Class Inc', 'Premium Brands',
                     'Quality Goods', 'Superior Services', 'Advanced Systems', 'Modern Tech',
                     'Innovation Labs', 'Future Corp', 'Next Gen Inc', 'Digital Solutions']
    
    cities = ['New York', 'Los Angeles', 'Chicago', 'Houston', 'Phoenix', 'Philadelphia',
              'San Antonio', 'San Diego', 'Dallas', 'San Jose', 'Austin', 'Jacksonville']
    
    customers_data = []
    for i, name in enumerate(customer_names):
        email = f"contact@{name.lower().replace(' ', '')}.com"
        phone = f"555-{random.randint(100,999)}-{random.randint(1000,9999)}"
        city = random.choice(cities)
        created_date = (datetime.now() - timedelta(days=random.randint(1, 730))).date()
        customers_data.append((name, email, phone, f"{random.randint(100,9999)} Main St", city, 'USA', created_date))
    
    cursor.executemany("""
        INSERT INTO customers (customer_name, email, phone, address, city, country, created_date)
        VALUES (?, ?, ?, ?, ?, ?, ?)
    """, customers_data)
    
    # Insert Products
    products_data = [
        ('Laptop Pro 15', 'Electronics', 1299.99, 50),
        ('Wireless Mouse', 'Electronics', 29.99, 200),
        ('Mechanical Keyboard', 'Electronics', 89.99, 150),
        ('4K Monitor', 'Electronics', 399.99, 75),
        ('Office Chair', 'Furniture', 249.99, 100),
        ('Desk Lamp', 'Furniture', 39.99, 300),
        ('Standing Desk', 'Furniture', 599.99, 40),
        ('Notebook Set', 'Office Supplies', 19.99, 500),
        ('Pen Set', 'Office Supplies', 12.99, 1000),
        ('File Organizer', 'Office Supplies', 34.99, 200),
        ('Coffee Maker', 'Appliances', 79.99, 80),
        ('Water Bottle', 'Accessories', 24.99, 400),
        ('Backpack', 'Accessories', 59.99, 150),
        ('USB Drive 64GB', 'Electronics', 19.99, 300),
        ('Webcam HD', 'Electronics', 69.99, 120),
        ('Headphones', 'Electronics', 149.99, 90),
        ('Tablet 10"', 'Electronics', 299.99, 60),
        ('Smartphone Case', 'Accessories', 24.99, 250),
        ('Screen Protector', 'Accessories', 14.99, 350),
        ('Cable Organizer', 'Accessories', 9.99, 500),
    ]
    
    cursor.executemany("""
        INSERT INTO products (product_name, category, unit_price, stock_quantity)
        VALUES (?, ?, ?, ?)
    """, products_data)
    
    # Insert Orders with Order Items
    employee_ids = [row[0] for row in cursor.execute("SELECT employee_id FROM employees").fetchall()]
    customer_ids = [row[0] for row in cursor.execute("SELECT customer_id FROM customers").fetchall()]
    product_ids = [row[0] for row in cursor.execute("SELECT product_id FROM products").fetchall()]
    
    # Create some orders with gaps in sequence for gap-finding exercises
    order_ids_to_create = list(range(1, 101))
    # Remove some random IDs to create gaps
    for _ in range(15):
        order_ids_to_create.remove(random.choice(order_ids_to_create))
    
    orders_created = []
    for order_num in range(1, 86):  # Create 85 orders (some will have gaps)
        customer_id = random.choice(customer_ids)
        employee_id = random.choice(employee_ids)
        order_date = (datetime.now() - timedelta(days=random.randint(1, 365))).date()
        
        # Insert order
        cursor.execute("""
            INSERT INTO orders (customer_id, employee_id, order_date, total_amount, status)
            VALUES (?, ?, ?, 0, 'Completed')
        """, (customer_id, employee_id, order_date))
        order_id = cursor.lastrowid
        
        # Add 1-5 items per order
        num_items = random.randint(1, 5)
        total_amount = 0
        
        for _ in range(num_items):
            product_id = random.choice(product_ids)
            quantity = random.randint(1, 5)
            
            # Get product price
            cursor.execute("SELECT unit_price FROM products WHERE product_id = ?", (product_id,))
            unit_price = cursor.fetchone()[0]
            
            line_total = quantity * unit_price
            total_amount += line_total
            
            cursor.execute("""
                INSERT INTO order_items (order_id, product_id, quantity, unit_price)
                VALUES (?, ?, ?, ?)
            """, (order_id, product_id, quantity, unit_price))
        
        # Update order total
        cursor.execute("""
            UPDATE orders SET total_amount = ? WHERE order_id = ?
        """, (total_amount, order_id))
        
        orders_created.append(order_id)
    
    # Insert Sales records
    for _ in range(200):
        employee_id = random.choice(employee_ids)
        product_id = random.choice(product_ids)
        sale_date = (datetime.now() - timedelta(days=random.randint(1, 180))).date()
        quantity = random.randint(1, 10)
        
        cursor.execute("SELECT unit_price FROM products WHERE product_id = ?", (product_id,))
        unit_price = cursor.fetchone()[0]
        total_amount = quantity * unit_price
        
        cursor.execute("""
            INSERT INTO sales (employee_id, product_id, sale_date, quantity, unit_price, total_amount)
            VALUES (?, ?, ?, ?, ?, ?)
        """, (employee_id, product_id, sale_date, quantity, unit_price, total_amount))
    
    # Insert Sequences table with gaps (for gap-finding exercises)
    sequence_values = list(range(1, 101))
    # Remove some to create gaps
    for _ in range(20):
        sequence_values.remove(random.choice(sequence_values))
    
    sequences_data = []
    for seq_id in sequence_values:
        created_date = (datetime.now() - timedelta(days=random.randint(1, 365))).date()
        sequences_data.append((seq_id, f"Value-{seq_id}", created_date))
    
    cursor.executemany("""
        INSERT INTO sequences (sequence_id, sequence_value, created_date)
        VALUES (?, ?, ?)
    """, sequences_data)
    
    # Create Indexes
    print("Creating indexes...")
    
    indexes = [
        "CREATE INDEX IF NOT EXISTS idx_employees_department ON employees(department_id)",
        "CREATE INDEX IF NOT EXISTS idx_employees_salary ON employees(salary)",
        "CREATE INDEX IF NOT EXISTS idx_employees_manager ON employees(manager_id)",
        "CREATE INDEX IF NOT EXISTS idx_orders_customer ON orders(customer_id)",
        "CREATE INDEX IF NOT EXISTS idx_orders_employee ON orders(employee_id)",
        "CREATE INDEX IF NOT EXISTS idx_orders_date ON orders(order_date)",
        "CREATE INDEX IF NOT EXISTS idx_order_items_order ON order_items(order_id)",
        "CREATE INDEX IF NOT EXISTS idx_order_items_product ON order_items(product_id)",
        "CREATE INDEX IF NOT EXISTS idx_products_category ON products(category)",
        "CREATE INDEX IF NOT EXISTS idx_sales_employee ON sales(employee_id)",
        "CREATE INDEX IF NOT EXISTS idx_sales_product ON sales(product_id)",
        "CREATE INDEX IF NOT EXISTS idx_sales_date ON sales(sale_date)",
    ]
    
    for index_sql in indexes:
        cursor.execute(index_sql)
    
    # Commit and close
    conn.commit()
    conn.close()
    
    print(f"\nDatabase '{DB_FILE}' created successfully!")
    print(f"Tables created: departments, employees, customers, products, orders, order_items, sales, sequences")
    print(f"Sample data inserted for practice.")

if __name__ == "__main__":
    create_database()

