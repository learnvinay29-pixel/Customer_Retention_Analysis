--Check consistency

-- 18. Check distinct customer segments
SELECT 
DISTINCT Segment
FROM silver.Orders

-- 19. Check distinct regions
SELECT 
DISTINCT Region
FROM silver.Orders

-- 20. Check distinct shipping modes
SELECT 
DISTINCT Ship_Mode
FROM silver.Orders

-- 21. Check distinct categories
SELECT 
DISTINCT Category
FROM silver.Orders


