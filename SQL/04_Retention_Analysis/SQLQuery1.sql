--Prepare the cleaned dataset

DROP TABLE IF EXISTS #CleanedOrders;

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
    AND Order_Date <= '2026-12-29';

SELECT 
COUNT(*) AS Cleaned_Total_Records
FROM #CleanedOrders

--Monthly active customers

SELECT
    DATEFROMPARTS(
        YEAR(Order_Date),
        MONTH(Order_Date),
        1
    ) AS Activity_Month,
    COUNT(DISTINCT Clean_Customer_ID) AS Active_Customers,
    COUNT(DISTINCT Clean_Order_ID) AS Total_Orders,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit
FROM #CleanedOrders
GROUP BY
    YEAR(Order_Date),
    MONTH(Order_Date)
ORDER BY Activity_Month


--Identify new and returning customers

WITH CustomerFirstPurchase AS
(
    SELECT
        Clean_Customer_ID,
        MIN(Order_Date) AS First_Order_Date
    FROM #CleanedOrders
    GROUP BY Clean_Customer_ID
),

MonthlyCustomerActivity AS
(
    SELECT DISTINCT
        Clean_Customer_ID,
        DATEFROMPARTS(
            YEAR(Order_Date),
            MONTH(Order_Date),
            1
        ) AS Activity_Month
    FROM #CleanedOrders
),

CustomerClassification AS
(
    SELECT
        MCA.Activity_Month,
        MCA.Clean_Customer_ID,
        CASE
            WHEN DATEFROMPARTS(
                YEAR(CFP.First_Order_Date),
                MONTH(CFP.First_Order_Date),
                1
            ) = MCA.Activity_Month
            THEN 'New Customer'
            ELSE 'Returning Customer'
        END AS Customer_Type
    FROM MonthlyCustomerActivity MCA
    INNER JOIN CustomerFirstPurchase CFP
        ON MCA.Clean_Customer_ID = CFP.Clean_Customer_ID
)

SELECT
    Activity_Month,

    SUM(
        CASE WHEN Customer_Type = 'New Customer'
        THEN 1 ELSE 0 END
    ) AS New_Customers,

    SUM(
        CASE WHEN Customer_Type = 'Returning Customer'
        THEN 1 ELSE 0 END
    ) AS Returning_Customers,

    COUNT(*) AS Total_Active_Customers

FROM CustomerClassification
GROUP BY Activity_Month
ORDER BY Activity_Month

--Identify each customer's cohort

WITH CustomerFirstPurchase AS
(
    SELECT
        Clean_Customer_ID,
        MIN(Order_Date) AS First_Order_Date
    FROM #CleanedOrders
    GROUP BY Clean_Customer_ID
)

SELECT
    Clean_Customer_ID,
    First_Order_Date,

    DATEFROMPARTS(
        YEAR(First_Order_Date),
        MONTH(First_Order_Date),
        1
    ) AS Cohort_Month

FROM CustomerFirstPurchase
ORDER BY Cohort_Month, Clean_Customer_ID

--Calculate customer activity by cohort

WITH CustomerFirstPurchase AS
(
    SELECT
        Clean_Customer_ID,
        MIN(Order_Date) AS First_Order_Date
    FROM #CleanedOrders
    GROUP BY Clean_Customer_ID
),

CustomerCohort AS
(
    SELECT
        Clean_Customer_ID,

        DATEFROMPARTS(
            YEAR(First_Order_Date),
            MONTH(First_Order_Date),
            1
        ) AS Cohort_Month

    FROM CustomerFirstPurchase
),

MonthlyActivity AS
(
    SELECT DISTINCT
        Clean_Customer_ID,

        DATEFROMPARTS(
            YEAR(Order_Date),
            MONTH(Order_Date),
            1
        ) AS Activity_Month

    FROM #CleanedOrders
),

CohortActivity AS
(
    SELECT
        CC.Cohort_Month,
        MA.Activity_Month,
        CC.Clean_Customer_ID,

        DATEDIFF(
            MONTH,
            CC.Cohort_Month,
            MA.Activity_Month
        ) AS Months_Since_First_Purchase

    FROM CustomerCohort CC
    INNER JOIN MonthlyActivity MA
        ON CC.Clean_Customer_ID = MA.Clean_Customer_ID
)

SELECT
    Cohort_Month,
    Months_Since_First_Purchase,
    COUNT(DISTINCT Clean_Customer_ID) AS Retained_Customers

FROM CohortActivity
GROUP BY
    Cohort_Month,
    Months_Since_First_Purchase
ORDER BY
    Cohort_Month,
    Months_Since_First_Purchase

--Calculate cohort retention percentages


WITH CustomerFirstPurchase AS
(
    SELECT
        Clean_Customer_ID,
        MIN(Order_Date) AS First_Order_Date
    FROM #CleanedOrders
    GROUP BY Clean_Customer_ID
),

CustomerCohort AS
(
    SELECT
        Clean_Customer_ID,

        DATEFROMPARTS(
            YEAR(First_Order_Date),
            MONTH(First_Order_Date),
            1
        ) AS Cohort_Month

    FROM CustomerFirstPurchase
),

MonthlyActivity AS
(
    SELECT DISTINCT
        Clean_Customer_ID,

        DATEFROMPARTS(
            YEAR(Order_Date),
            MONTH(Order_Date),
            1
        ) AS Activity_Month

    FROM #CleanedOrders
),

CohortActivity AS
(
    SELECT
        CC.Cohort_Month,
        MA.Activity_Month,
        CC.Clean_Customer_ID,

        DATEDIFF(
            MONTH,
            CC.Cohort_Month,
            MA.Activity_Month
        ) AS Months_Since_First_Purchase

    FROM CustomerCohort CC
    INNER JOIN MonthlyActivity MA
        ON CC.Clean_Customer_ID = MA.Clean_Customer_ID
),

CohortSize AS
(
    SELECT
        Cohort_Month,
        COUNT(DISTINCT Clean_Customer_ID) AS Original_Cohort_Size
    FROM CustomerCohort
    GROUP BY Cohort_Month
),

RetentionCounts AS
(
    SELECT
        Cohort_Month,
        Months_Since_First_Purchase,
        COUNT(DISTINCT Clean_Customer_ID) AS Retained_Customers
    FROM CohortActivity
    GROUP BY
        Cohort_Month,
        Months_Since_First_Purchase
)

SELECT
    RC.Cohort_Month,
    RC.Months_Since_First_Purchase,
    CS.Original_Cohort_Size,
    RC.Retained_Customers,

    CONCAT(CAST(
        RC.Retained_Customers * 100.0 /
        NULLIF(CS.Original_Cohort_Size, 0)
        AS decimal(10,2)
    ),' ','%') AS Retention_Percentage

FROM RetentionCounts RC
INNER JOIN CohortSize CS
    ON RC.Cohort_Month = CS.Cohort_Month

ORDER BY
    RC.Cohort_Month,
    RC.Months_Since_First_Purchase

--Identify customers who became inactive

WITH CustomerLastPurchase AS
(
    SELECT
        Clean_Customer_ID,
        Clean_Customer_Name,
        COUNT(DISTINCT Clean_Order_ID) AS Total_Orders,
        SUM(Sales) AS Total_Sales,
        SUM(Profit) AS Total_Profit,
        MAX(Order_Date) AS Last_Order_Date
    FROM #CleanedOrders
    GROUP BY
        Clean_Customer_ID,
        Clean_Customer_Name
),

LatestDataMonth AS
(
    SELECT
        MAX(
            DATEFROMPARTS(
                YEAR(Order_Date),
                MONTH(Order_Date),
                1
            )
        ) AS Latest_Month
    FROM #CleanedOrders
)

SELECT
    CLP.Clean_Customer_ID,
    CLP.Clean_Customer_Name,
    CLP.Total_Orders,
    CLP.Total_Sales,
    CLP.Total_Profit,
    CLP.Last_Order_Date,

    DATEDIFF(
        DAY,
        CLP.Last_Order_Date,
        '2026-12-29'
    ) AS Days_Since_Last_Purchase

FROM CustomerLastPurchase CLP
CROSS JOIN LatestDataMonth LDM
WHERE
    DATEFROMPARTS(
        YEAR(CLP.Last_Order_Date),
        MONTH(CLP.Last_Order_Date),
        1
    ) < LDM.Latest_Month
ORDER BY Days_Since_Last_Purchase DESC

--Monthly repeat customer rate

WITH CustomerFirstPurchase AS
(
    SELECT
        Clean_Customer_ID,
        MIN(Order_Date) AS First_Order_Date
    FROM #CleanedOrders
    GROUP BY Clean_Customer_ID
),

MonthlyCustomerActivity AS
(
    SELECT DISTINCT
        Clean_Customer_ID,

        DATEFROMPARTS(
            YEAR(Order_Date),
            MONTH(Order_Date),
            1
        ) AS Activity_Month

    FROM #CleanedOrders
),

MonthlyClassification AS
(
    SELECT
        MCA.Activity_Month,
        MCA.Clean_Customer_ID,

        CASE
            WHEN DATEFROMPARTS(
                YEAR(CFP.First_Order_Date),
                MONTH(CFP.First_Order_Date),
                1
            ) < MCA.Activity_Month
            THEN 1
            ELSE 0
        END AS Is_Returning_Customer

    FROM MonthlyCustomerActivity MCA
    INNER JOIN CustomerFirstPurchase CFP
        ON MCA.Clean_Customer_ID = CFP.Clean_Customer_ID
)

SELECT
    Activity_Month,
    COUNT(*) AS Total_Active_Customers,

    SUM(Is_Returning_Customer) AS Returning_Customers,

    ROUND(
        SUM(Is_Returning_Customer) * 100.0 /
        NULLIF(COUNT(*), 0),
        2
    ) AS Monthly_Repeat_Customer_Rate

FROM MonthlyClassification
GROUP BY Activity_Month
ORDER BY Activity_Month

--Clean up

DROP TABLE IF EXISTS #CleanedOrders

