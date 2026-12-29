--Customer contribution

-- 17. Top 10 customers by sales
SELECT TOP 10
    Customer_ID,
    SUM(Sales) AS Total_Sales
FROM silver.Orders
GROUP BY Customer_ID
ORDER BY Total_Sales DESC;


-- 18. Top 10 customers by profit
SELECT TOP 10
    Customer_ID,
    SUM(Profit) AS Total_Profit
FROM silver.Orders
GROUP BY Customer_ID
ORDER BY Total_Profit DESC;


-- 19. Customers with negative profit contribution
SELECT
    Customer_ID,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit
FROM silver.Orders
GROUP BY Customer_ID
HAVING SUM(Profit) < 0
ORDER BY Total_Profit;
