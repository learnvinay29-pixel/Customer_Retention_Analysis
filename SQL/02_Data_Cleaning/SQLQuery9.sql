--Duplicate records

-- 7. Check duplicate Row_ID values
SELECT 
	Row_ID,
	COUNT(*) Duplicate_Count
FROM silver.Orders
GROUP BY Row_ID
HAVING COUNT(*)>1


-- 8. Check duplicate combinations of order and product
SELECT 
	Order_ID,
	Product_ID,
	COUNT(*) Duplicate_Count
FROM silver.Orders
GROUP BY 
	Order_ID,
	Product_ID
HAVING COUNT(*)>1


-- 9. Check total distinct Row_ID values
SELECT 
COUNT(*) Total_Rows,
COUNT(DISTINCT Row_ID) Unique_Row_IDs
FROM silver.Orders

-- Identify suspected exact duplicate records:
SELECT
    Order_ID,
    Product_ID,
    COUNT(*) AS Duplicate_Count
FROM silver.Orders
GROUP BY
    Order_ID,
    Product_ID,
    Sales,
    Quantity,
    Discount,
    Profit
HAVING COUNT(*) > 1

