# SQL Mastery Guide for .NET Developers

A comprehensive guide to SQL concepts, best practices, and performance optimization for developers with 3+ years of experience.

## Table of Contents

1. [JOIN Operations](#join-operations)
2. [GROUP BY and Aggregations](#group-by-and-aggregations)
3. [WHERE vs HAVING](#where-vs-having)
4. [Subqueries](#subqueries)
5. [Views](#views)
6. [Stored Procedures](#stored-procedures)
7. [Functions](#functions)
8. [Execution Plans](#execution-plans)
9. [Indexes (Clustered vs Non-Clustered)](#indexes)
10. [ACID Properties](#acid-properties)
11. [Transactions](#transactions)
12. [Finding Gaps in Sequences](#finding-gaps-in-sequences)
13. [Common SQL Best Practices](#common-sql-best-practices)
14. [Additional Advanced Topics](#additional-advanced-topics)

---

## JOIN Operations

### Types of JOINs

1. **INNER JOIN**: Returns only matching records from both tables
2. **LEFT JOIN (LEFT OUTER JOIN)**: Returns all records from left table + matching from right
3. **RIGHT JOIN (RIGHT OUTER JOIN)**: Returns all records from right table + matching from left
4. **FULL OUTER JOIN**: Returns all records when there's a match in either table
5. **CROSS JOIN**: Cartesian product of both tables
6. **SELF JOIN**: Joining a table to itself

### Best Practices
- Always use explicit JOIN syntax (not comma-separated)
- Use appropriate JOIN type for your use case
- Join on indexed columns for better performance
- Use table aliases for readability
- Be careful with NULL values in JOIN conditions

**See**: `01_JOIN_Examples.sql`

---

## GROUP BY and Aggregations

### Common Aggregate Functions
- `COUNT()`: Count rows
- `SUM()`: Sum numeric values
- `AVG()`: Average of numeric values
- `MIN()`: Minimum value
- `MAX()`: Maximum value
- `GROUP_CONCAT()` / `STRING_AGG()`: Concatenate strings

### Key Points
- All non-aggregated columns in SELECT must be in GROUP BY
- Use HAVING to filter aggregated results
- GROUP BY can use multiple columns
- Consider NULL handling in aggregations

**See**: `02_GROUP_BY_Examples.sql`

---

## WHERE vs HAVING

### WHERE Clause
- Filters rows **before** grouping/aggregation
- Cannot use aggregate functions
- Applied to individual rows
- More efficient when filtering early

### HAVING Clause
- Filters rows **after** grouping/aggregation
- Can use aggregate functions
- Applied to groups
- Use only when filtering on aggregated values

### Best Practice
```sql
-- Good: Filter before grouping
SELECT department, AVG(salary) 
FROM employees 
WHERE salary > 30000  -- Filter individual rows
GROUP BY department;

-- Good: Filter after grouping
SELECT department, AVG(salary) 
FROM employees 
GROUP BY department
HAVING AVG(salary) > 50000;  -- Filter groups
```

**See**: `03_WHERE_HAVING_Examples.sql`

---

## Subqueries

### Types of Subqueries

1. **Scalar Subquery**: Returns single value
2. **Row Subquery**: Returns single row
3. **Column Subquery**: Returns single column
4. **Table Subquery**: Returns table (used in FROM clause)

### Subquery Types by Location

- **SELECT**: Scalar subquery
- **FROM**: Derived table / CTE alternative
- **WHERE**: Filtering with EXISTS, IN, comparison operators
- **HAVING**: Filtering aggregated groups

### Best Practices
- Prefer JOINs over subqueries when possible (usually faster)
- Use EXISTS instead of IN for large datasets
- Use CTEs (Common Table Expressions) for complex subqueries
- Avoid correlated subqueries in WHERE clauses when possible

**See**: `04_Subqueries_Examples.sql`

---

## Views

### Types of Views

1. **Simple View**: Based on single table
2. **Complex View**: Based on multiple tables, joins, aggregations
3. **Materialized View**: Physically stores data (not in SQLite)

### Benefits
- Simplify complex queries
- Provide security (hide sensitive columns)
- Abstract underlying schema changes
- Reusable query logic

### Best Practices
- Use views for frequently accessed complex queries
- Don't nest views too deeply (performance impact)
- Document view purpose and dependencies
- Consider indexed views for performance (SQL Server)

**See**: `05_Views_Examples.sql`

---

## Stored Procedures

### Benefits
- Encapsulate business logic
- Reduce network traffic
- Improve security (parameterized queries)
- Better performance (compiled and cached)
- Transaction management

### Best Practices
- Use parameterized queries (prevent SQL injection)
- Include error handling
- Document parameters and return values
- Keep procedures focused (single responsibility)
- Use meaningful names

**Note**: SQLite has limited stored procedure support. Examples use SQL Server syntax for reference.

**See**: `06_Stored_Procedures_Examples.sql`

---

## Functions

### Types of Functions

1. **Scalar Functions**: Return single value
2. **Table-Valued Functions**: Return table
3. **Aggregate Functions**: Work with groups
4. **Window Functions**: ROW_NUMBER(), RANK(), LAG(), LEAD(), etc.

### Window Functions (Advanced)
- `ROW_NUMBER()`: Sequential numbering
- `RANK()`: Ranking with gaps
- `DENSE_RANK()`: Ranking without gaps
- `LAG()` / `LEAD()`: Access previous/next row
- `SUM() OVER()`: Running totals
- `PARTITION BY`: Define window partitions

### Best Practices
- Use window functions instead of self-joins when possible
- Understand OVER() clause thoroughly
- Window functions execute after WHERE but before ORDER BY

**See**: `07_Functions_Examples.sql`

---

## Execution Plans

### Understanding Execution Plans

Execution plans show how the database engine executes your query:
- **Table Scan**: Reads entire table (slow)
- **Index Scan**: Reads index sequentially
- **Index Seek**: Direct lookup via index (fastest)
- **Hash Join**: Builds hash table for joining
- **Merge Join**: Merges sorted inputs
- **Nested Loop Join**: For small datasets

### How to Analyze
1. Look for table scans (usually bad)
2. Check index usage
3. Identify expensive operations (high cost %)
4. Look for missing index suggestions
5. Check join types and order

### Best Practices
- Always check execution plan for slow queries
- Create indexes based on plan suggestions
- Avoid functions on indexed columns in WHERE
- Use covering indexes when possible

**See**: `08_Execution_Plans_Guide.md`

---

## Indexes

### Clustered Index

- **One per table** (defines physical order)
- Data is stored in index order
- Primary key is typically clustered
- Fast for range queries
- Slower for inserts (maintains order)

### Non-Clustered Index

- **Multiple per table** (separate structure)
- Contains pointers to data rows
- Faster for inserts
- Can include additional columns (covering index)
- Requires additional lookup for data

### Index Best Practices

1. **Create indexes on**:
   - Foreign keys
   - Columns in WHERE clauses
   - Columns in JOIN conditions
   - Columns in ORDER BY

2. **Avoid indexes on**:
   - Frequently updated columns
   - Low cardinality columns (few unique values)
   - Small tables

3. **Composite Indexes**:
   - Order matters (most selective first)
   - Follow left-prefix rule

**See**: `09_Indexes_Examples.sql`

---

## ACID Properties

### Atomicity
- All operations succeed or all fail
- No partial transactions

### Consistency
- Database remains in valid state
- Constraints are maintained

### Isolation
- Concurrent transactions don't interfere
- Isolation levels: Read Uncommitted, Read Committed, Repeatable Read, Serializable

### Durability
- Committed changes persist
- Survives system failures

### Isolation Levels (SQL Server)

1. **Read Uncommitted**: No locks, dirty reads
2. **Read Committed**: Default, prevents dirty reads
3. **Repeatable Read**: Prevents non-repeatable reads
4. **Serializable**: Highest isolation, prevents phantom reads

**See**: `10_ACID_Transactions_Examples.sql`

---

## Transactions

### Transaction Control

```sql
BEGIN TRANSACTION;
-- Your SQL statements
COMMIT;  -- or ROLLBACK;
```

### Best Practices

1. **Keep transactions short**
   - Minimize lock duration
   - Reduce deadlock risk

2. **Handle errors properly**
   ```sql
   BEGIN TRY
       BEGIN TRANSACTION;
       -- operations
       COMMIT;
   END TRY
   BEGIN CATCH
       ROLLBACK;
       -- error handling
   END CATCH
   ```

3. **Use appropriate isolation level**
4. **Avoid long-running operations in transactions**
5. **Use savepoints for complex transactions**

**See**: `10_ACID_Transactions_Examples.sql`

---

## Finding Gaps in Sequences

Common problem: Finding missing numbers in a sequence.

### Methods

1. **Using ROW_NUMBER()**
2. **Using Recursive CTE**
3. **Using NOT EXISTS**
4. **Using Window Functions**

**See**: `11_Finding_Gaps_Examples.sql`

---

## Common SQL Best Practices

### 1. Use Parameterized Queries
```sql
-- BAD
SELECT * FROM users WHERE id = ' + userId;

-- GOOD
SELECT * FROM users WHERE id = @userId;
```

### 2. Avoid SELECT *
- Specify only needed columns
- Better performance
- Clearer intent

### 3. Use EXISTS instead of COUNT(*)
```sql
-- BAD
IF (SELECT COUNT(*) FROM orders WHERE customer_id = @id) > 0

-- GOOD
IF EXISTS (SELECT 1 FROM orders WHERE customer_id = @id)
```

### 4. Use Appropriate Data Types
- Use smallest appropriate type
- Avoid VARCHAR(MAX) when not needed
- Use DATE instead of DATETIME when time not needed

### 5. Index Strategy
- Index foreign keys
- Index frequently filtered columns
- Don't over-index (slows inserts)

### 6. Avoid Functions in WHERE Clauses
```sql
-- BAD (can't use index)
WHERE YEAR(created_date) = 2024

-- GOOD
WHERE created_date >= '2024-01-01' AND created_date < '2025-01-01'
```

### 7. Use UNION ALL instead of UNION when possible
- UNION removes duplicates (slower)
- UNION ALL is faster if duplicates don't matter

### 8. Limit Result Sets
- Use TOP/LIMIT appropriately
- Implement pagination
- Don't fetch unnecessary data

### 9. Use CTEs for Readability
- Break complex queries into parts
- Self-documenting
- Reusable within query

### 10. Normalize but Denormalize When Needed
- Normalize for data integrity
- Denormalize for performance (with caution)

**See**: `12_Best_Practices_Examples.sql`

---

## Additional Advanced Topics

### 1. Common Table Expressions (CTEs)
- Recursive CTEs for hierarchical data
- Multiple CTEs in single query
- Alternative to subqueries

### 2. PIVOT and UNPIVOT
- Transform rows to columns
- Useful for reporting

### 3. MERGE Statement
- Insert, update, or delete in one statement
- Upsert operations

### 4. Dynamic SQL
- Build queries programmatically
- Use with caution (security)

### 5. Query Optimization Techniques
- Query hints (use sparingly)
- Statistics and maintenance
- Partitioning strategies

### 6. Error Handling
- TRY-CATCH blocks
- Error logging
- Transaction rollback

**See**: `13_Advanced_Topics_Examples.sql`

---

## Database Setup

### Using the SQLite Database

1. **Install SQLite** (if not already installed)
   - Download from: https://www.sqlite.org/download.html
   - Or use DB Browser for SQLite: https://sqlitebrowser.org/

2. **Load the database**
   ```bash
   sqlite3 practice_database.db
   ```

3. **Run queries**
   - Open the database in your SQLite client
   - Execute queries from the SQL files
   - Experiment and modify queries

### Database Schema

The practice database includes:
- **Employees**: Employee information
- **Departments**: Department details
- **Orders**: Customer orders
- **OrderItems**: Order line items
- **Products**: Product catalog
- **Customers**: Customer information
- **Sales**: Sales transactions
- **Sequences**: Table for gap-finding exercises

---

## Practice Exercises

Try to solve these without looking at solutions:

1. Find employees who have never placed an order
2. Get department with highest average salary
3. Find products that have never been ordered
4. Calculate running total of sales by date
5. Find gaps in order sequence numbers
6. Get top 3 customers by total order value
7. Find employees with salary above department average
8. List all customers with their order counts (including zero)

---

## Resources

- [SQLite Documentation](https://www.sqlite.org/docs.html)
- [SQL Server Documentation](https://docs.microsoft.com/sql/)
- [Use The Index, Luke!](https://use-the-index-luke.com/)
- [SQL Performance Explained](https://sql-performance-explained.com/)

---

## Notes for .NET Developers

### ADO.NET Best Practices

1. **Always use parameterized queries**
   ```csharp
   using var cmd = new SqlCommand("SELECT * FROM Users WHERE Id = @id", connection);
   cmd.Parameters.AddWithValue("@id", userId);
   ```

2. **Use using statements** for connection disposal
3. **Connection pooling** is automatic in ADO.NET
4. **Use async methods** for database operations
5. **Handle exceptions** properly

### Entity Framework Considerations

- Understand how LINQ translates to SQL
- Use `.AsQueryable()` vs `.ToList()` appropriately
- Monitor generated SQL queries
- Use compiled queries for repeated operations
- Consider raw SQL for complex queries

---

## License

This is a learning resource. Feel free to use and modify as needed.

---

**Happy Learning! 🚀**

