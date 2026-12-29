--Customer purchase frequency

-- 14. Frequency Calculation
WITH Customer_Orders AS
(
    SELECT
        Customer_ID,
        COUNT(DISTINCT Order_ID) AS Total_Orders
    FROM silver.Orders
    GROUP BY Customer_ID
),

Customer_Frequency AS
(
    SELECT 
        Total_Orders,
        COUNT(*) AS Number_Of_Customers
    FROM Customer_Orders
    GROUP BY Total_Orders
)

SELECT 
    Total_Orders,
    Number_Of_Customers,
    CONCAT(ROUND(
        Number_Of_Customers * 100.0 /
        SUM(Number_Of_Customers) OVER(),
        2
    ),' ','%') AS Customer_Percentage
FROM Customer_Frequency
ORDER BY Total_Orders