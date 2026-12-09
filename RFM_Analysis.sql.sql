USE apexplanet_task2;
SHOW TABLES
DESCRIBE sales;

SELECT
    COUNT(DISTINCT Customer_ID) AS Total_Customers,
    MIN(Order_Date) AS First_Order_Date,
    MAX(Order_Date) AS Last_Order_Date
FROM sales

SELECT
    Customer_ID,
    DATEDIFF('2026-01-02', MAX(Order_Date)) AS Recency,
    COUNT(DISTINCT Order_ID) AS Frequency,
    ROUND(SUM(Total_Sales), 2) AS Monetary
FROM sales
GROUP BY Customer_ID
ORDER BY Customer_ID;

WITH RFM AS (
    SELECT
        Customer_ID,
        DATEDIFF('2026-01-02', MAX(Order_Date)) AS Recency,
        COUNT(DISTINCT Order_ID) AS Frequency,
        ROUND(SUM(Total_Sales), 2) AS Monetary
    FROM sales
    GROUP BY Customer_ID
),
Ranked_RFM AS (
    SELECT
        *,
        PERCENT_RANK() OVER (ORDER BY Recency ASC) AS R_Rank,
        PERCENT_RANK() OVER (ORDER BY Frequency ASC) AS F_Rank,
        PERCENT_RANK() OVER (ORDER BY Monetary ASC) AS M_Rank
    FROM RFM
)
SELECT
    Customer_ID,
    Recency,
    Frequency,
    Monetary,
    CASE
        WHEN R_Rank <= 0.2 THEN 5
        WHEN R_Rank <= 0.4 THEN 4
        WHEN R_Rank <= 0.6 THEN 3
        WHEN R_Rank <= 0.8 THEN 2
        ELSE 1
    END AS R_Score,
    CASE
        WHEN F_Rank <= 0.2 THEN 1
        WHEN F_Rank <= 0.4 THEN 2
        WHEN F_Rank <= 0.6 THEN 3
        WHEN F_Rank <= 0.8 THEN 4
        ELSE 5
    END AS F_Score,
    CASE
        WHEN M_Rank <= 0.2 THEN 1
        WHEN M_Rank <= 0.4 THEN 2
        WHEN M_Rank <= 0.6 THEN 3
        WHEN M_Rank <= 0.8 THEN 4
        ELSE 5
    END AS M_Score
FROM Ranked_RFM
ORDER BY Customer_ID;

WITH RFM AS (
    SELECT
        Customer_ID,
        DATEDIFF('2026-01-02', MAX(Order_Date)) AS Recency,
        COUNT(DISTINCT Order_ID) AS Frequency,
        ROUND(SUM(Total_Sales), 2) AS Monetary
    FROM sales
    GROUP BY Customer_ID
),
Ranked_RFM AS (
    SELECT *,
        PERCENT_RANK() OVER (ORDER BY Recency ASC) AS R_Rank,
        PERCENT_RANK() OVER (ORDER BY Frequency ASC) AS F_Rank,
        PERCENT_RANK() OVER (ORDER BY Monetary ASC) AS M_Rank
    FROM RFM
),
Scored_RFM AS (
    SELECT *,
        CASE
            WHEN R_Rank <= 0.2 THEN 5
            WHEN R_Rank <= 0.4 THEN 4
            WHEN R_Rank <= 0.6 THEN 3
            WHEN R_Rank <= 0.8 THEN 2
            ELSE 1
        END AS R_Score,
        CASE
            WHEN F_Rank <= 0.2 THEN 1
            WHEN F_Rank <= 0.4 THEN 2
            WHEN F_Rank <= 0.6 THEN 3
            WHEN F_Rank <= 0.8 THEN 4
            ELSE 5
        END AS F_Score,
        CASE
            WHEN M_Rank <= 0.2 THEN 1
            WHEN M_Rank <= 0.4 THEN 2
            WHEN M_Rank <= 0.6 THEN 3
            WHEN M_Rank <= 0.8 THEN 4
            ELSE 5
        END AS M_Score
    FROM Ranked_RFM
)
SELECT
    Customer_ID,
    Recency,
    Frequency,
    Monetary,
    R_Score,
    F_Score,
    M_Score,
    CONCAT(R_Score, F_Score, M_Score) AS RFM_Score,
    CASE
        WHEN R_Score >= 4 AND F_Score >= 4 AND M_Score >= 4
            THEN 'Champions'
        WHEN R_Score >= 3 AND F_Score >= 3
            THEN 'Loyal Customers'
        WHEN R_Score >= 4 AND F_Score <= 2
            THEN 'Potential Loyalists'
        WHEN R_Score <= 2 AND F_Score >= 3
            THEN 'At Risk'
        ELSE 'Lost Customers'
    END AS Customer_Segment
FROM Scored_RFM
ORDER BY Customer_ID;