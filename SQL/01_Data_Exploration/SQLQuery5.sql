--Monthly customer activity

-- 15. Monthly active customers
SELECT 
	DATETRUNC(MONTH,Order_Date) Order_Month,
	COUNT(DISTINCT Customer_ID) Active_Customers
FROM silver.Orders
GROUP BY DATETRUNC(MONTH,Order_Date)
ORDER BY Order_Month

-- 16. Monthly customer activity, orders, sales and profit
SELECT
	DATETRUNC(MONTH,Order_Date) Order_Month,
	COUNT(DISTINCT Customer_ID) Active_Customers,
	COUNT(DISTINCT Order_ID) Total_Orders,
	SUM(Sales) Total_Sales,
	SUM(Profit) Total_Profit
FROM silver.Orders
GROUP BY DATETRUNC(MONTH,Order_Date)
ORDER BY Order_Month
