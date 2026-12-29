--Prepare our cleaned dataset:

-- Remove the temporary table if it already exists
DROP TABLE IF EXISTS #CleanedOrders

-- Create a temporary cleaned dataset
SELECT
    *,
    TRIM(Customer_ID) AS Clean_Customer_ID,
    TRIM(Customer_Name) AS Clean_Customer_Name,
    TRIM(Order_ID) AS Clean_Order_ID
INTO #CleanedOrders
FROM silver.Orders
WHERE
    Customer_ID IS NOT NULL
    AND TRIM(Customer_ID) <> ''
    AND Order_ID IS NOT NULL
    AND TRIM(Order_ID) <> ''
    AND Order_Date IS NOT NULL
    AND Order_Date <= '2026-12-29'

-- Check cleaned dataset
SELECT COUNT(*) AS Cleaned_Total_Records
FROM #CleanedOrders

--Customer purchase overview:
SELECT
    Clean_Customer_ID,
    Clean_Customer_Name,
    COUNT(DISTINCT Clean_Order_ID) AS Total_Orders,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    SUM(Quantity) AS Total_Quantity,
    MIN(Order_Date) AS First_Order_Date,
    MAX(Order_Date) AS Last_Order_Date
FROM #CleanedOrders
GROUP BY
    Clean_Customer_ID,
    Clean_Customer_Name
ORDER BY Total_Sales DESC

--One-time vs repeat customers:

WITH CustomerOrders AS
(
    SELECT
        Clean_Customer_ID,
        Clean_Customer_Name,
        COUNT(DISTINCT Clean_Order_ID) AS Total_Orders
    FROM #CleanedOrders
    GROUP BY
        Clean_Customer_ID,
        Clean_Customer_Name
),

CustomerType AS
(
    SELECT
        Clean_Customer_ID,
        Clean_Customer_Name,
        Total_Orders,
        CASE
            WHEN Total_Orders = 1 THEN 'One-Time Customer'
            ELSE 'Repeat Customer'
        END AS Customer_Type
    FROM CustomerOrders
)

SELECT
    Customer_Type,
    COUNT(*) AS Number_Of_Customers,
    SUM(Total_Orders) AS Total_Orders
FROM CustomerType
GROUP BY Customer_Type

--Repeat purchase rate:

WITH CustomerOrders AS
(
    SELECT
        Clean_Customer_ID,
        COUNT(DISTINCT Clean_Order_ID) AS Total_Orders
    FROM #CleanedOrders
    GROUP BY Clean_Customer_ID
)

SELECT
    COUNT(*) AS Total_Customers,

    SUM(
        CASE
            WHEN Total_Orders > 1 THEN 1
            ELSE 0
        END
    ) AS Repeat_Customers,

    CONCAT(ROUND(
        SUM(
            CASE
                WHEN Total_Orders > 1 THEN 1.0
                ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ),' ','%') AS Repeat_Purchase_Rate_Percentage

FROM CustomerOrders

--Customer purchase frequency:

WITH CustomerOrders AS
(
    SELECT
        Clean_Customer_ID,
        COUNT(DISTINCT Clean_Order_ID) AS Total_Orders
    FROM #CleanedOrders
    GROUP BY Clean_Customer_ID
),

PurchaseFrequency AS
(
    SELECT
        Total_Orders,
        COUNT(*) AS Number_Of_Customers
    FROM CustomerOrders
    GROUP BY Total_Orders
)

SELECT
    Total_Orders,
    Number_Of_Customers,

    ROUND(
        Number_Of_Customers * 100.0 /
        SUM(Number_Of_Customers) OVER(),
        2
    ) AS Customer_Percentage

FROM PurchaseFrequency
ORDER BY Total_Orders

--Top 10 customers by sales:

SELECT TOP 10
    Clean_Customer_ID,
    Clean_Customer_Name,
    COUNT(DISTINCT Clean_Order_ID) AS Total_Orders,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit
FROM #CleanedOrders
GROUP BY
    Clean_Customer_ID,
    Clean_Customer_Name
ORDER BY Total_Sales DESC

--Top 10 customers by profit:

SELECT TOP 10
    Clean_Customer_ID,
    Clean_Customer_Name,
    COUNT(DISTINCT Clean_Order_ID) AS Total_Orders,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit
FROM #CleanedOrders
GROUP BY
    Clean_Customer_ID,
    Clean_Customer_Name
ORDER BY Total_Profit DESC

--Customers generating losses:

SELECT
    Clean_Customer_ID,
    Clean_Customer_Name,
    COUNT(DISTINCT Clean_Order_ID) AS Total_Orders,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit
FROM #CleanedOrders
GROUP BY
    Clean_Customer_ID,
    Clean_Customer_Name
HAVING SUM(Profit) < 0
ORDER BY Total_Profit ASC

--Customer analysis by segment:

SELECT
    Segment,
    COUNT(DISTINCT Clean_Customer_ID) AS Total_Customers,
    COUNT(DISTINCT Clean_Order_ID) AS Total_Orders,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit
FROM #CleanedOrders
GROUP BY Segment
ORDER BY Total_Sales DESC

--Customer analysis by region:

SELECT
    Region,
    COUNT(DISTINCT Clean_Customer_ID) AS Total_Customers,
    COUNT(DISTINCT Clean_Order_ID) AS Total_Orders,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit
FROM #CleanedOrders
GROUP BY Region
ORDER BY Total_Sales DESC

--Average order value by customer

WITH CustomerSales AS
(
    SELECT
        Clean_Customer_ID,
        Clean_Customer_Name,
        COUNT(DISTINCT Clean_Order_ID) AS Total_Orders,
        SUM(Sales) AS Total_Sales
    FROM #CleanedOrders
    GROUP BY
        Clean_Customer_ID,
        Clean_Customer_Name
)

SELECT
    Clean_Customer_ID,
    Clean_Customer_Name,
    Total_Orders,
    Total_Sales,

    ROUND(
        Total_Sales / NULLIF(Total_Orders, 0),
        2
    ) AS Average_Order_Value

FROM CustomerSales
ORDER BY Average_Order_Value DESC

--Clean up the temporary table:

DROP TABLE IF EXISTS #CleanedOrders

