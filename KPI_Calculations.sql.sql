USE apexplanet_task2;
SHOW TABLES
DESCRIBE sales;

#--Total Sales
SELECT
    ROUND(SUM(Total_Sales), 2) AS Total_Sales
FROM sales;

#--Total Orders
SELECT
    COUNT(DISTINCT Order_ID) AS Total_Orders
FROM sales;

#--Total Customers
SELECT
    COUNT(DISTINCT Customer_ID) AS Total_Customers
FROM sales;

#--Average Order Value
SELECT
    ROUND(
        SUM(Total_Sales) /
        COUNT(DISTINCT Order_ID),
        2
    ) AS Average_Order_Value
FROM sales;

#--Repeat Purchase Rate
WITH CustomerOrders AS (
    SELECT
        Customer_ID,
        COUNT(DISTINCT Order_ID) AS Order_Count
    FROM sales
    GROUP BY Customer_ID
)
SELECT
    SUM(CASE WHEN Order_Count > 1 THEN 1 ELSE 0 END)
        AS Repeat_Customers,
    COUNT(*) AS Total_Customers,
    ROUND(
        SUM(CASE WHEN Order_Count > 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*),
        2
    ) AS Repeat_Purchase_Rate
FROM CustomerOrders;