-- 22. Prepare clean customer order data

WITH Cleaned_Orders AS
(
    SELECT
        ROW_ID,
        Order_ID,
        Order_Date,
        Customer_ID,
        Customer_Name,
        Segment,
        Region,
        City,
        Category,
        Sub_Category,
        Product_ID,
        Product_Name,
        Sales,
        Quantity,
        Discount,
        Profit

    FROM silver.Orders

    WHERE
        Customer_ID IS NOT NULL
        AND Order_ID IS NOT NULL
        AND Order_Date IS NOT NULL
        AND LTRIM(RTRIM(Customer_ID)) <> ''
        AND LTRIM(RTRIM(Order_ID)) <> ''
)

SELECT *
FROM Cleaned_Orders