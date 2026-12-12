-- ============================================================
-- E-Commerce Customer Intelligence: Business Queries (SQLite)
-- Table: transactions (one row per invoice line)
-- Revenue = Quantity x Price (revenue, not profit)
-- Sales lines = IsSalesLine = 1 AND IsNonProduct = 0
-- ============================================================


-- 1. Monthly revenue and month-over-month growth (LAG)
WITH monthly_revenue AS (
    SELECT
        strftime('%Y-%m', InvoiceDate) AS InvoiceYearMonth,
        SUM(CASE WHEN IsSalesLine = 1 AND IsNonProduct = 0 THEN Revenue ELSE 0 END) AS MonthlyRevenue
    FROM transactions
    GROUP BY InvoiceYearMonth
)
SELECT
    InvoiceYearMonth,
    MonthlyRevenue,
    LAG(MonthlyRevenue) OVER (ORDER BY InvoiceYearMonth) AS PrevMonthRevenue,
    ROUND(
        (MonthlyRevenue - LAG(MonthlyRevenue) OVER (ORDER BY InvoiceYearMonth))
        / LAG(MonthlyRevenue) OVER (ORDER BY InvoiceYearMonth) * 100, 2
    ) AS MoM_GrowthPct
FROM monthly_revenue
ORDER BY InvoiceYearMonth;


-- 2a. Customer Pareto: cumulative revenue share (running SUM window)
WITH customer_revenue AS (
    SELECT "Customer ID" AS CustomerID, SUM(Revenue) AS TotalRevenue
    FROM transactions
    WHERE IsSalesLine = 1 AND IsNonProduct = 0 AND "Customer ID" IS NOT NULL
    GROUP BY "Customer ID"
),
ranked AS (
    SELECT
        CustomerID,
        TotalRevenue,
        SUM(TotalRevenue) OVER (ORDER BY TotalRevenue DESC) AS CumulativeRevenue,
        SUM(TotalRevenue) OVER () AS GrandTotalRevenue,
        ROW_NUMBER() OVER (ORDER BY TotalRevenue DESC) AS CustomerRank,
        COUNT(*) OVER () AS TotalCustomers
    FROM customer_revenue
)
SELECT
    CustomerID,
    TotalRevenue,
    CustomerRank,
    ROUND(CumulativeRevenue * 100.0 / GrandTotalRevenue, 2) AS CumulativeRevenuePct,
    ROUND(CustomerRank * 100.0 / TotalCustomers, 2) AS CustomerRankPct
FROM ranked
ORDER BY CustomerRank
LIMIT 20;


-- 2b. Customers needed to reach 80% of revenue
WITH customer_revenue AS (
    SELECT "Customer ID" AS CustomerID, SUM(Revenue) AS TotalRevenue
    FROM transactions
    WHERE IsSalesLine = 1 AND IsNonProduct = 0 AND "Customer ID" IS NOT NULL
    GROUP BY "Customer ID"
),
ranked AS (
    SELECT
        CustomerID, TotalRevenue,
        SUM(TotalRevenue) OVER (ORDER BY TotalRevenue DESC) AS CumulativeRevenue,
        SUM(TotalRevenue) OVER () AS GrandTotalRevenue,
        ROW_NUMBER() OVER (ORDER BY TotalRevenue DESC) AS CustomerRank,
        COUNT(*) OVER () AS TotalCustomers
    FROM customer_revenue
)
SELECT MIN(CustomerRank) AS CustomersNeededFor80Pct,
       ROUND(MIN(CustomerRank) * 100.0 / MAX(TotalCustomers), 2) AS PctOfCustomerBase
FROM ranked
WHERE CumulativeRevenue * 100.0 / GrandTotalRevenue >= 80;


-- 3. RFM scoring with NTILE
-- Note: snapshot = last transaction timestamp. The Python version uses that date + 1 day,
-- and NTILE breaks ties differently from pandas qcut, so a few boundary scores can differ.
WITH customer_base AS (
    SELECT
        "Customer ID" AS CustomerID,
        MAX(InvoiceDate) AS LastPurchaseDate,
        COUNT(DISTINCT Invoice) AS Frequency,
        SUM(Revenue) AS Monetary
    FROM transactions
    WHERE IsSalesLine = 1 AND IsNonProduct = 0 AND "Customer ID" IS NOT NULL
    GROUP BY "Customer ID"
),
snapshot AS (
    SELECT MAX(InvoiceDate) AS MaxDate FROM transactions
),
rfm_base AS (
    SELECT
        cb.CustomerID,
        CAST(julianday(s.MaxDate) - julianday(cb.LastPurchaseDate) AS INTEGER) AS Recency,
        cb.Frequency,
        cb.Monetary
    FROM customer_base cb
    CROSS JOIN snapshot s
)
SELECT
    CustomerID,
    Recency,
    Frequency,
    Monetary,
    NTILE(5) OVER (ORDER BY Recency DESC) AS R_Score,
    NTILE(5) OVER (ORDER BY Frequency ASC) AS F_Score,
    NTILE(5) OVER (ORDER BY Monetary ASC) AS M_Score
FROM rfm_base
ORDER BY Monetary DESC
LIMIT 15;


-- 4. Top products by revenue (RANK), excluding single-order artifacts
-- Groups by StockCode + Description, so description variants of one code are split.
WITH product_revenue AS (
    SELECT
        StockCode,
        Description,
        SUM(Revenue) AS TotalRevenue,
        COUNT(DISTINCT Invoice) AS NumOrders
    FROM transactions
    WHERE IsSalesLine = 1 AND IsNonProduct = 0
    GROUP BY StockCode, Description
)
SELECT
    StockCode,
    Description,
    TotalRevenue,
    NumOrders,
    RANK() OVER (ORDER BY TotalRevenue DESC) AS RevenueRank
FROM product_revenue
WHERE NumOrders >= 5
ORDER BY RevenueRank
LIMIT 15;


-- 5. Cancellation rate by product (line level; HAVING filters low-volume products)
SELECT
    StockCode,
    Description,
    COUNT(*) AS TotalLines,
    SUM(IsCancellation) AS CancelledLines,
    ROUND(SUM(IsCancellation) * 100.0 / COUNT(*), 2) AS CancellationRate
FROM transactions
WHERE IsNonProduct = 0
GROUP BY StockCode, Description
HAVING COUNT(*) >= 20
ORDER BY CancellationRate DESC
LIMIT 10;


-- 6. Country performance with revenue share (scalar subquery)
SELECT
    Country,
    SUM(Revenue) AS TotalRevenue,
    COUNT(DISTINCT Invoice) AS NumOrders,
    COUNT(DISTINCT "Customer ID") AS NumCustomers,
    ROUND(
        SUM(Revenue) * 100.0 /
        (SELECT SUM(Revenue) FROM transactions WHERE IsSalesLine = 1 AND IsNonProduct = 0),
        2
    ) AS RevenuePct
FROM transactions
WHERE IsSalesLine = 1 AND IsNonProduct = 0
GROUP BY Country
ORDER BY TotalRevenue DESC
LIMIT 10;
