--Database and dataset overview

-- 1. View sample records
SELECT TOP 10 *
FROM silver.Orders


-- 2. Total records
SELECT
    COUNT(*) AS Total_Records
FROM silver.Orders


-- 3. Total unique customers
SELECT
    COUNT(DISTINCT Customer_ID) AS Total_Customers
FROM silver.Orders


-- 4. Total unique orders
SELECT
    COUNT(DISTINCT Order_ID) AS Total_Orders
FROM silver.Orders


-- 5. Dataset date range
SELECT
    MIN(Order_Date) AS First_Order_Date,
    MAX(Order_Date) AS Last_Order_Date
FROM silver.Orders