# Database Schema Documentation

## Overview

The `practice_database.db` is a SQLite database designed for SQL practice and learning. It contains realistic sample data across multiple related tables.

## Entity Relationship Diagram

```
departments (1) ────< (many) employees
employees (1) ────< (many) employees (self-reference: manager)
employees (1) ────< (many) orders
customers (1) ────< (many) orders
orders (1) ────< (many) order_items
products (1) ────< (many) order_items
employees (1) ────< (many) sales
products (1) ────< (many) sales
```

## Tables

### departments

Stores department information.

| Column | Type | Description |
|--------|------|-------------|
| department_id | INTEGER | Primary Key, Auto-increment |
| department_name | TEXT | Department name (NOT NULL) |
| location | TEXT | Office location |
| budget | DECIMAL(10,2) | Department budget |
| created_date | DATE | Creation date (default: CURRENT_DATE) |

**Sample Data**: 6 departments (Sales, IT, HR, Finance, Marketing, Operations)

**Indexes**: None (small table)

---

### employees

Stores employee information with department and manager relationships.

| Column | Type | Description |
|--------|------|-------------|
| employee_id | INTEGER | Primary Key, Auto-increment |
| first_name | TEXT | First name (NOT NULL) |
| last_name | TEXT | Last name (NOT NULL) |
| email | TEXT | Email address (UNIQUE) |
| salary | DECIMAL(10,2) | Annual salary |
| department_id | INTEGER | Foreign Key → departments.department_id |
| manager_id | INTEGER | Foreign Key → employees.employee_id (self-reference) |
| hire_date | DATE | Date of hire |
| is_active | INTEGER | Active status (1 = active, 0 = inactive, default: 1) |

**Sample Data**: ~56 employees across 6 departments

**Indexes**:
- `idx_employees_department` on `department_id`
- `idx_employees_salary` on `salary`
- `idx_employees_manager` on `manager_id`

---

### customers

Stores customer information.

| Column | Type | Description |
|--------|------|-------------|
| customer_id | INTEGER | Primary Key, Auto-increment |
| customer_name | TEXT | Customer name (NOT NULL) |
| email | TEXT | Email address |
| phone | TEXT | Phone number |
| address | TEXT | Street address |
| city | TEXT | City |
| country | TEXT | Country |
| created_date | DATE | Account creation date (default: CURRENT_DATE) |

**Sample Data**: 20 customers

**Indexes**: None

---

### products

Stores product catalog information.

| Column | Type | Description |
|--------|------|-------------|
| product_id | INTEGER | Primary Key, Auto-increment |
| product_name | TEXT | Product name (NOT NULL) |
| category | TEXT | Product category |
| unit_price | DECIMAL(10,2) | Price per unit |
| stock_quantity | INTEGER | Available stock |
| is_active | INTEGER | Active status (1 = active, 0 = inactive, default: 1) |
| description | TEXT | Product description |

**Sample Data**: 20 products across multiple categories (Electronics, Furniture, Office Supplies, Appliances, Accessories)

**Indexes**:
- `idx_products_category` on `category`

---

### orders

Stores customer orders.

| Column | Type | Description |
|--------|------|-------------|
| order_id | INTEGER | Primary Key, Auto-increment |
| customer_id | INTEGER | Foreign Key → customers.customer_id |
| employee_id | INTEGER | Foreign Key → employees.employee_id |
| order_date | DATE | Order date |
| total_amount | DECIMAL(10,2) | Total order amount |
| status | TEXT | Order status (default: 'Completed') |

**Sample Data**: ~85 orders (intentionally has gaps in sequence for gap-finding exercises)

**Indexes**:
- `idx_orders_customer` on `customer_id`
- `idx_orders_employee` on `employee_id`
- `idx_orders_date` on `order_date`

---

### order_items

Stores individual line items for each order.

| Column | Type | Description |
|--------|------|-------------|
| order_item_id | INTEGER | Primary Key, Auto-increment |
| order_id | INTEGER | Foreign Key → orders.order_id |
| product_id | INTEGER | Foreign Key → products.product_id |
| quantity | INTEGER | Quantity ordered |
| unit_price | DECIMAL(10,2) | Price per unit at time of order |

**Sample Data**: Multiple items per order (1-5 items per order)

**Indexes**:
- `idx_order_items_order` on `order_id`
- `idx_order_items_product` on `product_id`

---

### sales

Stores sales transaction records (alternative to orders for different analysis patterns).

| Column | Type | Description |
|--------|------|-------------|
| sale_id | INTEGER | Primary Key, Auto-increment |
| employee_id | INTEGER | Foreign Key → employees.employee_id |
| product_id | INTEGER | Foreign Key → products.product_id |
| sale_date | DATE | Sale date |
| quantity | INTEGER | Quantity sold |
| unit_price | DECIMAL(10,2) | Price per unit |
| total_amount | DECIMAL(10,2) | Total sale amount |

**Sample Data**: 200 sales records

**Indexes**:
- `idx_sales_employee` on `employee_id`
- `idx_sales_product` on `product_id`
- `idx_sales_date` on `sale_date`

---

### sequences

Stores sequence values with intentional gaps for gap-finding exercises.

| Column | Type | Description |
|--------|------|-------------|
| sequence_id | INTEGER | Primary Key |
| sequence_value | TEXT | Sequence value text |
| created_date | DATE | Creation date |

**Sample Data**: Sequence 1-100 with ~20 gaps removed

**Indexes**: None

---

## Data Characteristics

### Intentional Design Features

1. **Gaps in Sequences**: 
   - `order_id` has gaps for gap-finding exercises
   - `sequences` table has gaps for practice

2. **Hierarchical Data**:
   - Employees have managers (self-referencing)
   - Departments have multiple employees

3. **Realistic Relationships**:
   - Customers place multiple orders
   - Orders have multiple items
   - Employees process multiple orders
   - Products appear in multiple orders

4. **Date Ranges**:
   - Orders span last 365 days
   - Employees hired over last 5 years
   - Sales over last 180 days

## Common Query Patterns

### Joins
- Employees ↔ Departments
- Orders ↔ Customers ↔ Employees
- Orders ↔ Order Items ↔ Products

### Aggregations
- Sales by department
- Revenue by customer
- Orders by month
- Products by category

### Window Functions
- Salary rankings
- Running totals
- Month-over-month comparisons

### Gap Finding
- Missing order IDs
- Date gaps in orders
- Sequence gaps

## Statistics

- **Total Tables**: 8
- **Total Indexes**: 12
- **Total Records**: ~500+ across all tables
- **Database Size**: ~120 KB

## Maintenance

### Regenerating Data

To regenerate the database with fresh random data:

```bash
python create_database.py
```

### Updating Statistics

SQLite statistics can be updated with:

```sql
ANALYZE;
```

### Backup

To backup the database:

```bash
# Command line
sqlite3 practice_database.db ".backup backup.db"

# Or copy the file
copy practice_database.db practice_database_backup.db
```

## Notes for Practice

1. **Gaps**: Order IDs and sequence IDs have intentional gaps for practice
2. **NULLs**: Some employees may not have managers (NULL manager_id)
3. **Dates**: All dates are in the past relative to creation time
4. **Relationships**: All foreign keys are properly maintained
5. **Indexes**: Indexes are created for common query patterns

## Sample Queries to Get Started

```sql
-- Count records in each table
SELECT 'departments' AS table_name, COUNT(*) AS count FROM departments
UNION ALL
SELECT 'employees', COUNT(*) FROM employees
UNION ALL
SELECT 'customers', COUNT(*) FROM customers
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'orders', COUNT(*) FROM orders;

-- View sample data
SELECT * FROM employees LIMIT 5;
SELECT * FROM orders LIMIT 5;
SELECT * FROM products LIMIT 5;
```

---

**Last Updated**: Database created with sample data for SQL practice.

