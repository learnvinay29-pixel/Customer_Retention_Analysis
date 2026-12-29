--Understand customer distribution

-- 6. Customers by segment
SELECT
    Segment,
    COUNT(DISTINCT Customer_ID) AS Total_Customers
FROM silver.Orders
GROUP BY Segment
ORDER BY Total_Customers DESC


-- 7. Customers by region
SELECT
    Region,
    COUNT(DISTINCT Customer_ID) AS Total_Customers
FROM silver.Orders
GROUP BY Region
ORDER BY Total_Customers DESC


-- 8. Available customer segments
SELECT DISTINCT
    Segment
FROM silver.Orders


-- 9. Available regions
SELECT DISTINCT
    Region
FROM silver.Orders



