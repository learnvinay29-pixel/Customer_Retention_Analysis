--Date and numerical validation

-- 13. Check invalid or unusual order dates
SELECT *
FROM silver.Orders
WHERE Order_Date IS NULL OR Order_Date> GETDATE()

-- Affected Orders:
SELECT
    Order_ID,
    COUNT(*) AS Product_Rows,
    MIN(Order_Date) AS Order_Date,
    MIN(Ship_Date) AS Ship_Date
FROM silver.Orders
WHERE Order_Date > GETDATE()
GROUP BY Order_ID
ORDER BY Order_Date

-- Check whether any other future dates exist
SELECT
    COUNT(*) AS Future_Records,
    COUNT(DISTINCT Order_ID) AS Future_Orders,
    MIN(Order_Date) AS First_Future_Order,
    MAX(Order_Date) AS Last_Future_Order
FROM silver.Orders
WHERE Order_Date > GETDATE()

--Update Query:
SELECT *
FROM silver.Orders
WHERE Order_Date IS NULL OR Order_Date < GETDATE()

-- 14. Check zero or negative sales
SELECT *
FROM silver.Orders
WHERE Sales <= 0

-- 15. Check negative profit
SELECT *
FROM silver.Orders
WHERE Profit < 0

-- 16. Check missing or unusual quantities
SELECT *
FROM silver.Orders
WHERE Quantity IS NULL OR Quantity <= 0

-- 17. Check discount values
SELECT *
FROM silver.Orders
WHERE Discount IS NULL OR Discount < 0 OR Discount > 1






