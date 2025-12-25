# Quick Start Guide

## Getting Started with SQL Practice

### Prerequisites

1. **SQLite** - Download from https://www.sqlite.org/download.html
   - Or use DB Browser for SQLite (GUI): https://sqlitebrowser.org/
   - Or use command-line tools

2. **Python** (optional) - If you want to regenerate the database
   - Python 3.6+ required

### Using the Database

#### Option 1: DB Browser for SQLite (Recommended for Beginners)

1. Download and install DB Browser for SQLite
2. Open DB Browser
3. Click "Open Database"
4. Select `practice_database.db`
5. Go to "Execute SQL" tab
6. Copy and paste queries from the SQL files
7. Click "Execute SQL" (F5)

#### Option 2: Command Line (SQLite CLI)

```bash
# Open the database
sqlite3 practice_database.db

# Run a query
SELECT * FROM employees LIMIT 5;

# Execute a SQL file
.read 01_JOIN_Examples.sql

# Exit
.quit
```

#### Option 3: Python (for .NET developers familiar with Python)

```python
import sqlite3

conn = sqlite3.connect('practice_database.db')
cursor = conn.cursor()

# Execute a query
cursor.execute("SELECT * FROM employees LIMIT 5")
results = cursor.fetchall()
for row in results:
    print(row)

conn.close()
```

### Database Schema

The practice database contains:

1. **departments** - 6 departments
2. **employees** - ~56 employees with managers
3. **customers** - 20 customers
4. **products** - 20 products across categories
5. **orders** - ~85 orders (with intentional gaps for exercises)
6. **order_items** - Order line items
7. **sales** - 200 sales records
8. **sequences** - Sequence table with gaps for gap-finding exercises

### Learning Path

1. **Start with JOINs** (`01_JOIN_Examples.sql`)
   - Understand different JOIN types
   - Practice with real data

2. **Learn GROUP BY** (`02_GROUP_BY_Examples.sql`)
   - Aggregations and grouping

3. **Master WHERE vs HAVING** (`03_WHERE_HAVING_Examples.sql`)
   - Understand the difference

4. **Practice Subqueries** (`04_Subqueries_Examples.sql`)
   - Various subquery patterns

5. **Explore Views** (`05_Views_Examples.sql`)
   - Create and use views

6. **Study Functions** (`07_Functions_Examples.sql`)
   - Especially window functions

7. **Understand Indexes** (`09_Indexes_Examples.sql`)
   - Performance optimization

8. **Learn Transactions** (`10_ACID_Transactions_Examples.sql`)
   - ACID properties

9. **Find Gaps** (`11_Finding_Gaps_Examples.sql`)
   - Sequence gap detection

10. **Best Practices** (`12_Best_Practices_Examples.sql`)
    - Common patterns and optimizations

### Practice Exercises

Try these without looking at solutions first:

1. Find employees who have never placed an order
2. Get the department with the highest average salary
3. Find products that have never been ordered
4. Calculate running total of sales by date
5. Find gaps in order sequence numbers
6. Get top 3 customers by total order value
7. Find employees with salary above department average
8. List all customers with their order counts (including zero)

### Regenerating the Database

If you want fresh data:

```bash
python create_database.py
```

This will recreate the database with new random data.

### Tips for .NET Developers

1. **Use Parameterized Queries**
   ```csharp
   using var cmd = new SqlCommand("SELECT * FROM employees WHERE department_id = @deptId", connection);
   cmd.Parameters.AddWithValue("@deptId", departmentId);
   ```

2. **Connection Management**
   ```csharp
   using var connection = new SqliteConnection(connectionString);
   connection.Open();
   // Your code here
   ```

3. **Async Operations**
   ```csharp
   await connection.OpenAsync();
   await cmd.ExecuteReaderAsync();
   ```

### Common SQLite Commands

```sql
-- View table structure
.schema employees

-- List all tables
.tables

-- Show table info
PRAGMA table_info(employees);

-- Enable headers
.headers on

-- Enable column mode
.mode column

-- Export query results
.output results.txt
SELECT * FROM employees;
.output stdout
```

### Next Steps

1. Work through each SQL file in order
2. Modify the queries to experiment
3. Try the practice exercises
4. Read the README.md for detailed explanations
5. Check execution plans for your queries

Happy Learning! 🚀

