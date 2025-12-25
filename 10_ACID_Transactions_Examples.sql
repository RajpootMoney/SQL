-- ============================================
-- ACID PROPERTIES AND TRANSACTIONS
-- ============================================

-- Database: practice_database.db
-- Purpose: Demonstrate ACID properties and transaction management

-- ============================================
-- 1. ACID Properties Overview
-- ============================================

-- ATOMICITY: All operations succeed or all fail
-- CONSISTENCY: Database remains in valid state
-- ISOLATION: Concurrent transactions don't interfere
-- DURABILITY: Committed changes persist

-- ============================================
-- 2. Basic Transaction Control
-- ============================================

-- SQLite transaction example
BEGIN TRANSACTION;

INSERT INTO employees (first_name, last_name, email, salary, department_id, hire_date)
VALUES ('John', 'Doe', 'john.doe@example.com', 50000, 1, date('now'));

UPDATE departments 
SET budget = budget + 50000 
WHERE department_id = 1;

-- Commit the transaction
COMMIT;

-- Or rollback if error
-- ROLLBACK;

-- ============================================
-- 3. Transaction with Error Handling
-- ============================================

-- SQLite doesn't have TRY-CATCH, but you can use savepoints
BEGIN TRANSACTION;

INSERT INTO employees (first_name, last_name, email, salary, department_id, hire_date)
VALUES ('Jane', 'Smith', 'jane.smith@example.com', 60000, 1, date('now'));

-- Create savepoint
SAVEPOINT before_update;

UPDATE departments 
SET budget = budget + 60000 
WHERE department_id = 1;

-- If error occurs, rollback to savepoint
-- ROLLBACK TO SAVEPOINT before_update;

COMMIT;

-- ============================================
-- 4. SQL Server Transaction Example
-- ============================================

/*
BEGIN TRY
    BEGIN TRANSACTION;
    
    INSERT INTO employees (first_name, last_name, email, salary, department_id)
    VALUES ('John', 'Doe', 'john.doe@example.com', 50000, 1);
    
    UPDATE departments 
    SET budget = budget + 50000 
    WHERE department_id = 1;
    
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    
    -- Handle error
    SELECT 
        ERROR_NUMBER() AS ErrorNumber,
        ERROR_MESSAGE() AS ErrorMessage;
END CATCH
*/

-- ============================================
-- 5. Isolation Levels
-- ============================================

-- SQL Server Isolation Levels:

-- READ UNCOMMITTED (lowest isolation)
/*
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
-- Allows dirty reads, no locks
*/

-- READ COMMITTED (default)
/*
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
-- Prevents dirty reads, allows non-repeatable reads
*/

-- REPEATABLE READ
/*
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
-- Prevents non-repeatable reads, allows phantom reads
*/

-- SERIALIZABLE (highest isolation)
/*
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
-- Highest isolation, prevents all concurrency issues
*/

-- SQLite uses SERIALIZABLE by default

-- ============================================
-- 6. Transaction Isolation Examples
-- ============================================

-- Example: Transfer money between accounts (atomicity)
BEGIN TRANSACTION;

-- Deduct from source
UPDATE accounts 
SET balance = balance - 1000 
WHERE account_id = 1;

-- Add to destination
UPDATE accounts 
SET balance = balance + 1000 
WHERE account_id = 2;

-- Both must succeed or both fail
COMMIT;

-- ============================================
-- 7. Consistency Example
-- ============================================

-- Ensure referential integrity
BEGIN TRANSACTION;

-- Insert order
INSERT INTO orders (customer_id, employee_id, order_date, total_amount)
VALUES (1, 1, date('now'), 1000);

-- Get the order_id (SQLite)
-- In SQL Server: SET @OrderId = SCOPE_IDENTITY();

-- Insert order items
INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES (last_insert_rowid(), 1, 2, 500);

-- If any constraint fails, entire transaction rolls back
COMMIT;

-- ============================================
-- 8. Isolation Example - Preventing Dirty Reads
-- ============================================

-- Transaction 1 (SQL Server example):
/*
BEGIN TRANSACTION;
UPDATE employees SET salary = 100000 WHERE employee_id = 1;
-- Don't commit yet
*/

-- Transaction 2 (with READ COMMITTED):
/*
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
BEGIN TRANSACTION;
SELECT salary FROM employees WHERE employee_id = 1;
-- Won't see uncommitted 100000, sees old value
COMMIT;
*/

-- ============================================
-- 9. Deadlock Prevention
-- ============================================

-- Best practices to avoid deadlocks:
-- 1. Access tables in same order
-- 2. Keep transactions short
-- 3. Use appropriate isolation level
-- 4. Avoid user interaction in transactions

-- Example: Consistent table access order
BEGIN TRANSACTION;

-- Always access employees first, then departments
UPDATE employees SET salary = salary + 1000 WHERE employee_id = 1;
UPDATE departments SET budget = budget - 1000 WHERE department_id = 1;

COMMIT;

-- ============================================
-- 10. Nested Transactions (SQL Server)
-- ============================================

/*
-- SQL Server supports nested transactions
BEGIN TRANSACTION;  -- Level 1
    BEGIN TRANSACTION;  -- Level 2
        INSERT INTO employees ...
        COMMIT;  -- Doesn't actually commit, just decrements level
    COMMIT;  -- Actually commits
*/

-- SQLite doesn't support true nested transactions
-- Use SAVEPOINT instead

-- ============================================
-- 11. Savepoints (SQLite)
-- ============================================

BEGIN TRANSACTION;

INSERT INTO employees (first_name, last_name, email, salary, department_id, hire_date)
VALUES ('Test', 'User', 'test@example.com', 40000, 1, date('now'));

SAVEPOINT sp1;

UPDATE employees SET salary = 50000 WHERE email = 'test@example.com';

-- Rollback to savepoint (undoes update, keeps insert)
-- ROLLBACK TO SAVEPOINT sp1;

COMMIT;

-- ============================================
-- 12. Transaction Best Practices
-- ============================================

-- ✅ DO:
-- 1. Keep transactions short
-- 2. Handle errors properly
-- 3. Use appropriate isolation level
-- 4. Access tables in consistent order
-- 5. Commit or rollback explicitly

-- ❌ DON'T:
-- 1. Leave transactions open
-- 2. Have user interaction in transactions
-- 3. Perform long-running operations in transactions
-- 4. Use unnecessarily high isolation levels
-- 5. Ignore transaction errors

-- ============================================
-- 13. Example: Order Processing Transaction
-- ============================================

-- Complete order processing with transaction
BEGIN TRANSACTION;

-- 1. Create order
INSERT INTO orders (customer_id, employee_id, order_date, total_amount)
VALUES (1, 1, date('now'), 1500);

-- 2. Insert order items
INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES 
    (last_insert_rowid(), 1, 2, 500),
    (last_insert_rowid(), 2, 1, 500);

-- 3. Update inventory (if you have inventory table)
-- UPDATE products SET stock_quantity = stock_quantity - 2 WHERE product_id = 1;
-- UPDATE products SET stock_quantity = stock_quantity - 1 WHERE product_id = 2;

-- 4. Update customer total
-- UPDATE customers SET total_spent = total_spent + 1500 WHERE customer_id = 1;

COMMIT;

-- ============================================
-- 14. Example: Batch Update with Transaction
-- ============================================

BEGIN TRANSACTION;

-- Update multiple employees
UPDATE employees 
SET salary = salary * 1.10 
WHERE department_id = 1 AND salary < 50000;

-- Update department budget
UPDATE departments 
SET budget = budget * 1.05 
WHERE department_id = 1;

COMMIT;

-- ============================================
-- 15. ACID Property Verification
-- ============================================

-- Atomicity: Test with constraint violation
BEGIN TRANSACTION;

INSERT INTO employees (first_name, last_name, email, salary, department_id, hire_date)
VALUES ('Valid', 'User', 'valid@example.com', 50000, 1, date('now'));

-- This will fail (assuming unique constraint on email)
INSERT INTO employees (first_name, last_name, email, salary, department_id, hire_date)
VALUES ('Duplicate', 'User', 'valid@example.com', 50000, 1, date('now'));

-- If error occurs, ROLLBACK - first insert is also undone (atomicity)
-- ROLLBACK;

-- ============================================
-- 16. Practice Exercises
-- ============================================

-- Exercise 1: Create a transaction that transfers an order between customers
-- Exercise 2: Implement a transaction with savepoints for partial rollback
-- Exercise 3: Create a transaction that updates related tables atomically
-- Exercise 4: Handle transaction errors properly in your application code

