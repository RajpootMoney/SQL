# SQL Practice Exercises

Practice exercises to test your SQL knowledge. Try to solve these without looking at the solution files first!

## Difficulty Levels

- 🟢 Beginner
- 🟡 Intermediate  
- 🔴 Advanced

## JOIN Exercises

### Exercise 1: Find Employees Without Departments 🟢
Find all employees who don't have an assigned department.

### Exercise 2: Customer Order History 🟡
List all customers with their complete order history, including customers who have never placed an order.

### Exercise 3: Products Never Ordered 🟢
Find all products that have never been ordered.

### Exercise 4: Department Sales Summary 🟡
Create a report showing each department with:
- Total number of orders processed
- Total revenue generated
- Average order value
- Include departments with no sales

## GROUP BY Exercises

### Exercise 5: Top Customers by Revenue 🟡
Find the top 5 customers by total spending, showing:
- Customer name
- Total orders
- Total spent
- Average order value

### Exercise 6: Monthly Sales Trends 🟡
Create a monthly sales report showing:
- Month
- Total orders
- Total revenue
- Number of unique customers
- Average order value

### Exercise 7: Product Performance 🟡
For each product category, show:
- Category name
- Number of products
- Total quantity sold
- Total revenue
- Average price

### Exercise 8: Department Salary Analysis 🟢
Show each department with:
- Employee count
- Average salary
- Minimum salary
- Maximum salary
- Salary range (max - min)

## WHERE vs HAVING Exercises

### Exercise 9: High-Value Recent Orders 🟡
Find customers who placed orders in the last 3 months AND have total spending > $1000.

### Exercise 10: Departments with High Earners 🟡
Find departments where:
- Employees have salary > $40000 (individual filter)
- Average salary > $50000 (group filter)

## Subquery Exercises

### Exercise 11: Above Average Earners 🟢
Find employees earning more than the company average salary.

### Exercise 12: Second Highest Salary 🟡
Find the employee with the second highest salary in each department.

### Exercise 13: Customers Above Category Average 🟡
Find customers whose average order value is above the overall average order value.

### Exercise 14: Products Ordered by All Customers 🟢
Find products that have been ordered by at least 5 different customers.

## Window Functions Exercises

### Exercise 15: Salary Rankings 🟢
Show employees with their:
- Salary rank within department
- Salary rank overall
- Difference from department average

### Exercise 16: Running Totals 🟡
Calculate running total of sales by date.

### Exercise 17: Month-over-Month Growth 🟡
Show monthly sales with:
- Current month revenue
- Previous month revenue
- Month-over-month change
- Percentage change

### Exercise 18: Top 3 Per Department 🟡
Find top 3 highest paid employees in each department.

## Gap Finding Exercises

### Exercise 19: Missing Order IDs 🟢
Find all missing order IDs in the sequence (gaps in order_id).

### Exercise 20: Date Gaps 🟡
Find date ranges where no orders were placed (gaps > 7 days).

### Exercise 21: Next Available ID 🟢
Find the next available order_id (first gap, or max + 1 if no gaps).

## Advanced Exercises

### Exercise 22: Customer Lifetime Value 🔴
Calculate customer lifetime value showing:
- Customer name
- First order date
- Last order date
- Total orders
- Total spent
- Average days between orders
- Customer segment (based on spending)

### Exercise 23: Employee Performance Report 🔴
Create a comprehensive employee performance report:
- Employee name
- Department
- Number of orders processed
- Total revenue generated
- Average order value
- Performance rank in department
- Performance rank overall

### Exercise 24: Product Recommendation Engine 🔴
Find products frequently bought together:
- Product A
- Product B
- Number of times bought together
- Percentage of orders containing both

### Exercise 25: Sales Funnel Analysis 🔴
Analyze the sales funnel:
- Number of customers
- Number of customers who placed orders
- Conversion rate
- Average orders per customer
- Average revenue per customer

## Transaction Exercises

### Exercise 26: Safe Order Creation 🟡
Write a transaction that:
1. Creates a new order
2. Adds order items
3. Updates product stock (if you add stock tracking)
4. Updates customer total spent
5. Handles errors properly

### Exercise 27: Batch Salary Update 🟡
Create a transaction that:
1. Updates salaries for a department
2. Updates department budget
3. Logs the changes (if you create a log table)
4. Rolls back on any error

## Index Optimization Exercises

### Exercise 28: Analyze Query Performance 🟡
1. Run a complex query
2. Check execution plan
3. Identify missing indexes
4. Create appropriate indexes
5. Compare performance

### Exercise 29: Covering Index Design 🔴
Design covering indexes for these common queries:
- Employee lookup by department and salary range
- Order lookup by customer and date range
- Product lookup by category and price range

## Best Practices Exercises

### Exercise 30: Query Refactoring 🔴
Take a complex nested subquery and refactor it to:
1. Use CTEs for readability
2. Use JOINs instead of subqueries where possible
3. Optimize with proper indexes
4. Add comments for clarity

## Solutions

Try to solve these exercises first! Solutions can be found by:
1. Experimenting with the database
2. Reviewing the example SQL files
3. Using EXPLAIN QUERY PLAN to understand execution
4. Consulting SQL documentation

## Tips

1. **Start Simple**: Begin with basic queries and add complexity
2. **Test Incrementally**: Test each part of your query
3. **Use EXPLAIN**: Check execution plans for performance
4. **Read Error Messages**: They often point to the solution
5. **Experiment**: Try different approaches to the same problem

## Additional Challenges

### Challenge 1: Pivot Table
Create a pivot table showing monthly sales by department (rows = months, columns = departments).

### Challenge 2: Recursive Hierarchy
If you add manager relationships, create a query showing the full management hierarchy.

### Challenge 3: Time Series Analysis
Create a query showing sales trends with moving averages and forecasts.

### Challenge 4: Data Quality Check
Write queries to find:
- Duplicate records
- Missing required data
- Data inconsistencies
- Orphaned records

Good luck with your practice! 🚀

