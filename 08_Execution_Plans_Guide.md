# Execution Plans Guide

## Understanding Query Execution Plans

Execution plans show how the database engine executes your SQL queries. They are essential for query optimization.

## Key Concepts

### 1. What is an Execution Plan?

An execution plan is a step-by-step breakdown of how the database will execute your query. It shows:
- Which indexes are used
- How tables are joined
- The order of operations
- Estimated costs

### 2. How to View Execution Plans

#### SQLite
```sql
-- Explain query plan
EXPLAIN QUERY PLAN SELECT * FROM employees WHERE department_id = 1;

-- More detailed explanation
EXPLAIN SELECT * FROM employees WHERE department_id = 1;
```

#### SQL Server
```sql
-- Text execution plan
SET SHOWPLAN_TEXT ON;
SELECT * FROM employees WHERE department_id = 1;
SET SHOWPLAN_TEXT OFF;

-- Graphical execution plan (in SSMS)
-- Press Ctrl+M or click "Include Actual Execution Plan"
```

#### PostgreSQL
```sql
EXPLAIN ANALYZE SELECT * FROM employees WHERE department_id = 1;
```

### 3. Reading Execution Plans

#### Common Operations

1. **Table Scan / Full Table Scan**
   - Reads entire table row by row
   - Usually slow, especially for large tables
   - Look for: "SCAN TABLE employees"

2. **Index Scan**
   - Reads index sequentially
   - Better than table scan, but not optimal
   - Look for: "SEARCH TABLE employees USING INDEX"

3. **Index Seek**
   - Direct lookup using index
   - Fastest for point lookups
   - Look for: "SEARCH TABLE employees USING INDEX"

4. **Hash Join**
   - Builds hash table for joining
   - Good for large, unsorted datasets
   - Look for: "HASH JOIN"

5. **Nested Loop Join**
   - For each row in outer table, scan inner table
   - Good for small datasets
   - Look for: "LOOP JOIN"

6. **Merge Join**
   - Merges two sorted inputs
   - Efficient when inputs are sorted
   - Look for: "MERGE JOIN"

### 4. Cost Analysis

Execution plans show estimated costs:
- **Cost %**: Relative cost of each operation
- Focus on operations with high cost percentages
- Look for operations taking > 10% of total cost

### 5. Key Metrics to Watch

- **Rows Examined**: Should match rows returned (if not, inefficient)
- **Index Usage**: Check if indexes are being used
- **Sort Operations**: Can be expensive
- **Table Scans**: Usually indicate missing indexes

## Common Issues and Solutions

### Issue 1: Table Scan on Large Table

**Problem:**
```
SCAN TABLE employees
```

**Solution:**
- Create index on filtered column
- Add WHERE clause conditions that can use index

### Issue 2: Missing Index

**Problem:**
- High cost on join or filter operation
- Table scan instead of index seek

**Solution:**
- Create appropriate index
- Check index statistics are up to date

### Issue 3: Functions on Indexed Columns

**Problem:**
```sql
WHERE YEAR(order_date) = 2024  -- Can't use index on order_date
```

**Solution:**
```sql
WHERE order_date >= '2024-01-01' AND order_date < '2025-01-01'
```

### Issue 4: Implicit Conversions

**Problem:**
- Comparing different data types forces conversion
- Prevents index usage

**Solution:**
- Ensure data types match
- Use proper parameter types

## Best Practices

1. **Always check execution plan for slow queries**
2. **Look for table scans** - usually the biggest problem
3. **Check index usage** - ensure indexes are being used
4. **Review join types** - nested loops for small, hash for large
5. **Watch for sorts** - can be expensive, consider indexes
6. **Check estimated vs actual rows** - large differences indicate statistics issues

## Example Analysis

### Query:
```sql
SELECT e.first_name, d.department_name
FROM employees e
INNER JOIN departments d ON e.department_id = d.department_id
WHERE e.salary > 50000;
```

### Good Execution Plan:
- Index seek on employees (salary index)
- Index seek on departments (department_id index)
- Merge join
- Low cost, few rows examined

### Bad Execution Plan:
- Table scan on employees
- Table scan on departments
- Hash join
- High cost, many rows examined

## Tools

- **SQLite**: Use EXPLAIN QUERY PLAN
- **SQL Server**: SQL Server Management Studio (SSMS)
- **PostgreSQL**: EXPLAIN ANALYZE
- **MySQL**: EXPLAIN
- **Oracle**: EXPLAIN PLAN

## Additional Resources

- [Use The Index, Luke!](https://use-the-index-luke.com/)
- Database-specific documentation for execution plan operators
- Query optimization guides for your specific database

