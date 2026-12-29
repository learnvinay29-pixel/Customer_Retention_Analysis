--Missing values

-- 5. Check missing values in important columns
SELECT
    COUNT(*) AS Total_Rows,

    SUM(CASE WHEN Customer_ID IS NULL THEN 1 ELSE 0 END)
        AS Missing_Customer_ID,

    SUM(CASE WHEN Order_ID IS NULL THEN 1 ELSE 0 END)
        AS Missing_Order_ID,

    SUM(CASE WHEN Order_Date IS NULL THEN 1 ELSE 0 END)
        AS Missing_Order_Date,

    SUM(CASE WHEN Sales IS NULL THEN 1 ELSE 0 END)
        AS Missing_Sales,

    SUM(CASE WHEN Profit IS NULL THEN 1 ELSE 0 END)
        AS Missing_Profit,

    SUM(CASE WHEN Segment IS NULL THEN 1 ELSE 0 END)
        AS Missing_Segment,

    SUM(CASE WHEN Region IS NULL THEN 1 ELSE 0 END)
        AS Missing_Region

FROM silver.Orders

-- 6. Find rows with missing critical information
SELECT *
FROM silver.Orders
WHERE
    Customer_ID IS NULL
    OR Order_ID IS NULL
    OR Order_Date IS NULL