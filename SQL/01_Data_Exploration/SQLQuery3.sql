--Customer purchasing behaviour

-- 10. Orders, sales and profit per customer
SELECT
    Customer_ID,
    COUNT(DISTINCT Order_ID) AS Total_Orders,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit
FROM silver.Orders
GROUP BY Customer_ID
ORDER BY Total_Sales DESC

-- 11. One-time and repeat customer classification
WITH Customer_Orders AS
(
    SELECT
        Customer_ID,
        COUNT(DISTINCT Order_ID) AS Total_Orders
    FROM silver.Orders
    GROUP BY Customer_ID
)

SELECT
    Customer_ID,
    Total_Orders,
    CASE
        WHEN Total_Orders = 1 THEN 'One-Time Customer'
        ELSE 'Repeat Customer'
    END AS Customer_Type
FROM Customer_Orders
ORDER BY Total_Orders DESC

-- 12. Total one-time and repeat customers
WITH Customer_Orders AS
(
    SELECT
        Customer_ID,
        COUNT(DISTINCT Order_ID) AS Total_Orders
    FROM silver.Orders
    GROUP BY Customer_ID
)

SELECT
    COUNT(*) AS Total_Customers,

    SUM(CASE
        WHEN Total_Orders = 1 THEN 1
        ELSE 0
    END) AS One_Time_Customers,

    SUM(CASE
        WHEN Total_Orders > 1 THEN 1
        ELSE 0
    END) AS Repeat_Customers

FROM Customer_Orders;


-- 13. Repeat purchase rate
WITH Customer_Orders AS
(
    SELECT
        Customer_ID,
        COUNT(DISTINCT Order_ID) AS Total_Orders
    FROM silver.Orders
    GROUP BY Customer_ID
)

SELECT
    COUNT(*) AS Total_Customers,

    SUM(CASE
        WHEN Total_Orders > 1 THEN 1
        ELSE 0
    END) AS Repeat_Customers,

    CAST(
        SUM(CASE
            WHEN Total_Orders > 1 THEN 1.0
            ELSE 0
        END) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Repeat_Purchase_Rate

FROM Customer_Orders
