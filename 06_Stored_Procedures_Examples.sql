-- ============================================
-- STORED PROCEDURES - Examples and Best Practices
-- ============================================

-- Database: practice_database.db
-- Purpose: Demonstrate stored procedures

-- NOTE: SQLite has limited stored procedure support
-- These examples show SQL Server syntax for reference
-- SQLite uses user-defined functions instead

-- ============================================
-- 1. Basic Stored Procedure
-- ============================================

-- SQL Server Syntax:
/*
CREATE PROCEDURE sp_GetEmployeesByDepartment
    @DepartmentId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        e.employee_id,
        e.first_name,
        e.last_name,
        e.salary,
        d.department_name
    FROM employees e
    INNER JOIN departments d ON e.department_id = d.department_id
    WHERE e.department_id = @DepartmentId
    ORDER BY e.salary DESC;
END;

-- Execute:
EXEC sp_GetEmployeesByDepartment @DepartmentId = 1;
*/

-- ============================================
-- 2. Stored Procedure with Multiple Parameters
-- ============================================

/*
CREATE PROCEDURE sp_GetOrdersByDateRange
    @StartDate DATE,
    @EndDate DATE,
    @CustomerId INT = NULL  -- Optional parameter
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        o.order_id,
        o.order_date,
        c.customer_name,
        o.total_amount
    FROM orders o
    INNER JOIN customers c ON o.customer_id = c.customer_id
    WHERE o.order_date BETWEEN @StartDate AND @EndDate
      AND (@CustomerId IS NULL OR o.customer_id = @CustomerId)
    ORDER BY o.order_date DESC;
END;

-- Execute:
EXEC sp_GetOrdersByDateRange 
    @StartDate = '2024-01-01',
    @EndDate = '2024-12-31',
    @CustomerId = 5;
*/

-- ============================================
-- 3. Stored Procedure with Output Parameters
-- ============================================

/*
CREATE PROCEDURE sp_GetDepartmentStats
    @DepartmentId INT,
    @EmployeeCount INT OUTPUT,
    @AvgSalary DECIMAL(10,2) OUTPUT,
    @TotalPayroll DECIMAL(10,2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        @EmployeeCount = COUNT(*),
        @AvgSalary = AVG(salary),
        @TotalPayroll = SUM(salary)
    FROM employees
    WHERE department_id = @DepartmentId;
END;

-- Execute:
DECLARE @EmpCount INT;
DECLARE @AvgSal DECIMAL(10,2);
DECLARE @TotalPay DECIMAL(10,2);

EXEC sp_GetDepartmentStats 
    @DepartmentId = 1,
    @EmployeeCount = @EmpCount OUTPUT,
    @AvgSalary = @AvgSal OUTPUT,
    @TotalPayroll = @TotalPay OUTPUT;

SELECT @EmpCount AS EmployeeCount, @AvgSal AS AvgSalary, @TotalPay AS TotalPayroll;
*/

-- ============================================
-- 4. Stored Procedure with Return Value
-- ============================================

/*
CREATE PROCEDURE sp_CheckCustomerExists
    @CustomerId INT
AS
BEGIN
    IF EXISTS (SELECT 1 FROM customers WHERE customer_id = @CustomerId)
        RETURN 1;  -- Customer exists
    ELSE
        RETURN 0;  -- Customer doesn't exist
END;

-- Execute:
DECLARE @Result INT;
EXEC @Result = sp_CheckCustomerExists @CustomerId = 5;
SELECT @Result AS CustomerExists;
*/

-- ============================================
-- 5. Stored Procedure with Error Handling
-- ============================================

/*
CREATE PROCEDURE sp_UpdateEmployeeSalary
    @EmployeeId INT,
    @NewSalary DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Validate salary
        IF @NewSalary < 0
        BEGIN
            RAISERROR('Salary cannot be negative', 16, 1);
            RETURN;
        END
        
        -- Update salary
        UPDATE employees
        SET salary = @NewSalary
        WHERE employee_id = @EmployeeId;
        
        IF @@ROWCOUNT = 0
        BEGIN
            RAISERROR('Employee not found', 16, 1);
            RETURN;
        END
        
        COMMIT TRANSACTION;
        SELECT 'Salary updated successfully' AS Result;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        
        SELECT 
            ERROR_NUMBER() AS ErrorNumber,
            ERROR_MESSAGE() AS ErrorMessage,
            ERROR_SEVERITY() AS ErrorSeverity;
    END CATCH
END;
*/

-- ============================================
-- 6. Stored Procedure with Transactions
-- ============================================

/*
CREATE PROCEDURE sp_CreateOrderWithItems
    @CustomerId INT,
    @EmployeeId INT,
    @OrderDate DATE,
    @OrderItems OrderItemType READONLY  -- Table-valued parameter
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        DECLARE @OrderId INT;
        DECLARE @TotalAmount DECIMAL(10,2) = 0;
        
        -- Calculate total
        SELECT @TotalAmount = SUM(quantity * unit_price)
        FROM @OrderItems;
        
        -- Insert order
        INSERT INTO orders (customer_id, employee_id, order_date, total_amount)
        VALUES (@CustomerId, @EmployeeId, @OrderDate, @TotalAmount);
        
        SET @OrderId = SCOPE_IDENTITY();
        
        -- Insert order items
        INSERT INTO order_items (order_id, product_id, quantity, unit_price)
        SELECT @OrderId, product_id, quantity, unit_price
        FROM @OrderItems;
        
        COMMIT TRANSACTION;
        
        SELECT @OrderId AS OrderId, @TotalAmount AS TotalAmount;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        
        THROW;
    END CATCH
END;
*/

-- ============================================
-- 7. Stored Procedure with Conditional Logic
-- ============================================

/*
CREATE PROCEDURE sp_GetEmployeeInfo
    @EmployeeId INT = NULL,
    @DepartmentId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    IF @EmployeeId IS NOT NULL
    BEGIN
        -- Get specific employee
        SELECT 
            e.*,
            d.department_name
        FROM employees e
        LEFT JOIN departments d ON e.department_id = d.department_id
        WHERE e.employee_id = @EmployeeId;
    END
    ELSE IF @DepartmentId IS NOT NULL
    BEGIN
        -- Get all employees in department
        SELECT 
            e.*,
            d.department_name
        FROM employees e
        INNER JOIN departments d ON e.department_id = d.department_id
        WHERE e.department_id = @DepartmentId
        ORDER BY e.salary DESC;
    END
    ELSE
    BEGIN
        -- Get all employees
        SELECT 
            e.*,
            d.department_name
        FROM employees e
        LEFT JOIN departments d ON e.department_id = d.department_id
        ORDER BY e.employee_id;
    END
END;
*/

-- ============================================
-- 8. Stored Procedure Best Practices
-- ============================================

-- ✅ DO: Use parameterized queries (prevent SQL injection)
-- ✅ DO: Include error handling
-- ✅ DO: Use SET NOCOUNT ON for better performance
-- ✅ DO: Document parameters and return values
-- ✅ DO: Use meaningful names (sp_ prefix convention)
-- ✅ DO: Keep procedures focused (single responsibility)

-- ❌ DON'T: Use dynamic SQL without proper validation
-- ❌ DON'T: Create procedures that do too much
-- ❌ DON'T: Forget to handle NULL values
-- ❌ DON'T: Use SELECT * in production procedures

-- ============================================
-- 9. SQLite Alternative: User-Defined Functions
-- ============================================

-- SQLite doesn't support stored procedures, but you can use:
-- 1. Prepared statements in application code
-- 2. User-defined functions (requires programming language)

-- Example: Parameterized query (use in application)
-- SELECT * FROM employees WHERE department_id = ? AND salary > ?;

-- ============================================
-- 10. Stored Procedure for Reporting
-- ============================================

/*
CREATE PROCEDURE sp_GenerateSalesReport
    @StartDate DATE,
    @EndDate DATE,
    @DepartmentId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        d.department_name,
        COUNT(DISTINCT o.order_id) AS order_count,
        COUNT(oi.order_item_id) AS item_count,
        SUM(oi.quantity * oi.unit_price) AS total_revenue,
        AVG(oi.quantity * oi.unit_price) AS avg_line_value
    FROM orders o
    INNER JOIN employees e ON o.employee_id = e.employee_id
    INNER JOIN departments d ON e.department_id = d.department_id
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_date BETWEEN @StartDate AND @EndDate
      AND (@DepartmentId IS NULL OR d.department_id = @DepartmentId)
    GROUP BY d.department_id, d.department_name
    ORDER BY total_revenue DESC;
END;
*/

-- ============================================
-- 11. Stored Procedure with Cursor (Avoid if Possible)
-- ============================================

/*
-- Generally avoid cursors, use set-based operations instead
-- This is just for demonstration

CREATE PROCEDURE sp_ProcessEmployees
AS
BEGIN
    DECLARE @EmployeeId INT;
    DECLARE @Salary DECIMAL(10,2);
    
    DECLARE emp_cursor CURSOR FOR
    SELECT employee_id, salary
    FROM employees;
    
    OPEN emp_cursor;
    FETCH NEXT FROM emp_cursor INTO @EmployeeId, @Salary;
    
    WHILE @@FETCH_STATUS = 0
    BEGIN
        -- Process each employee
        PRINT 'Processing Employee: ' + CAST(@EmployeeId AS VARCHAR);
        
        FETCH NEXT FROM emp_cursor INTO @EmployeeId, @Salary;
    END
    
    CLOSE emp_cursor;
    DEALLOCATE emp_cursor;
END;
*/

-- ============================================
-- 12. Practice Exercises
-- ============================================

-- Exercise 1: Create a stored procedure to get top N customers by revenue
-- Exercise 2: Create a stored procedure to update product prices with validation
-- Exercise 3: Create a stored procedure to archive old orders
-- Exercise 4: Create a stored procedure with multiple result sets

