--Dataset inspection

-- 1. View sample records
SELECT TOP 10 *
FROM silver.Orders

-- 2. Check total records
SELECT 
COUNT(*) Total_Records
FROM silver.Orders

-- 3. Check unique customers
SELECT 
COUNT(DISTINCT Customer_ID) Unique_Customers
FROM silver.Orders

-- 4. Check unique orders
SELECT 
COUNT(DISTINCT Order_ID) Unique_Orders
FROM silver.Orders









