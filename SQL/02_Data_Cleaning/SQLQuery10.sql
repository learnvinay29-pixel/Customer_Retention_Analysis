--Invalid customer and order information

-- 10. Check blank customer IDs
SELECT *
FROM silver.Orders
WHERE Customer_ID IS NOT NULL AND LTRIM(RTRIM(Customer_ID)) = '' 

-- 11. Check blank order IDs
SELECT *
FROM silver.Orders
WHERE Order_ID IS NOT NULL AND LTRIM(RTRIM(Order_ID)) = '' 

-- 12. Check blank customer names
SELECT *
FROM silver.Orders
WHERE Customer_Name IS NOT NULL AND LTRIM(RTRIM(Customer_Name)) = '' 

