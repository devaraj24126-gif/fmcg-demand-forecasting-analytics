-- ============================================
-- FMCG Demand Forecasting & Stockout Risk Analytics
-- SQL Scripts: Table Creation + Analytical Queries
-- ============================================

-- ============================================
-- 1. TABLE CREATION
-- ============================================
CREATE TABLE FMCG_SALES (
    DATE_                       DATE NOT NULL,
    PRODUCT_CATEGORY            VARCHAR2(50) NOT NULL,
    SALES_VOLUME                NUMBER NOT NULL,
    PRICE                       NUMBER NOT NULL,
    PROMOTION                   NUMBER NOT NULL,
    STORE_LOCATION               VARCHAR2(50) NOT NULL,
    WEEKDAY                     NUMBER NOT NULL,
    SUPPLIER_COST                NUMBER NOT NULL,
    REPLENISHMENT_LEAD_TIME      NUMBER NOT NULL,
    STOCK_LEVEL                  NUMBER NOT NULL
);


-- ============================================
-- 2. QUERY 1: Total Sales by Product Category
-- Business question: which categories drive the most revenue/volume?
-- ============================================
SELECT
    PRODUCT_CATEGORY,
    SUM(SALES_VOLUME) AS total_sales
FROM FMCG_SALES
GROUP BY PRODUCT_CATEGORY;


-- ============================================
-- 3. QUERY 2: Promotion Lift
-- Business question: do promotions actually increase average sales?
-- PROMOTION = 0 -> no promotion running
-- PROMOTION = 1 -> promotion running
-- ============================================
SELECT
    PROMOTION,
    ROUND(AVG(SALES_VOLUME), 2) AS avg_sales
FROM FMCG_SALES
GROUP BY PROMOTION;


-- ============================================
-- 4. QUERY 3: Stockout Risk
-- Business question: which transactions are at risk of running out of stock
-- before the next supplier restock arrives?
--
-- Logic: estimate expected demand during the lead time window as
-- (SALES_VOLUME / 30) * REPLENISHMENT_LEAD_TIME (a rough daily-rate estimate),
-- then flag rows where current STOCK_LEVEL is below that expected demand.
-- ============================================
SELECT
    PRODUCT_CATEGORY,
    SALES_VOLUME,
    STOCK_LEVEL,
    REPLENISHMENT_LEAD_TIME
FROM FMCG_SALES
WHERE STOCK_LEVEL < (SALES_VOLUME / 30) * REPLENISHMENT_LEAD_TIME;

-- Variant: count of at-risk transactions by category (breakdown)
SELECT
    PRODUCT_CATEGORY,
    COUNT(*) AS risky_count
FROM FMCG_SALES
WHERE STOCK_LEVEL < (SALES_VOLUME / 30) * REPLENISHMENT_LEAD_TIME
GROUP BY PRODUCT_CATEGORY;


-- ============================================
-- 5. QUERY 4: Month-over-Month Sales Trend
-- Business question: how does total demand shift across the year?
-- Uses Oracle's EXTRACT() function to pull the month out of the DATE_ column
-- (no need to store Month as its own column - calculated on the fly).
-- ============================================
SELECT
    EXTRACT(MONTH FROM DATE_) AS sales_month,
    SUM(SALES_VOLUME) AS total_sales
FROM FMCG_SALES
GROUP BY EXTRACT(MONTH FROM DATE_)
ORDER BY sales_month;