-->  PHASE 5
-- Task 1: Create store dimension
CREATE TABLE analytics.dim_store AS
SELECT
    store,
    storetype,
    assortment,
    competitiondistance,
    competitionopensincemonth,
    competitionopensinceyear,
    promo2,
    promo2sinceweek,
    promo2sinceyear,
    promointerval
FROM staging.stg_store;


-- Task 2: Add store primary key
ALTER TABLE analytics.dim_store
ADD CONSTRAINT pk_dim_store PRIMARY KEY (store);


-- Task 3: Create date dimension
CREATE TABLE analytics.dim_date AS
WITH date_range AS (
    SELECT MIN(date) AS min_date, MAX(date) AS max_date
    FROM (
        SELECT date FROM staging.stg_train
        UNION ALL
        SELECT date FROM staging.stg_test
    ) AS all_dates
),
calendar AS (
    SELECT generate_series(
        min_date,
        max_date,
        INTERVAL '1 day'
    )::DATE AS date
    FROM date_range
)
SELECT
    date AS full_date,
    EXTRACT(YEAR FROM date)::INTEGER AS year,
    EXTRACT(QUARTER FROM date)::INTEGER AS quarter,
    EXTRACT(MONTH FROM date)::INTEGER AS month,
    TRIM(TO_CHAR(date, 'Month')) AS month_name,
    EXTRACT(WEEK FROM date)::INTEGER AS week_of_year,
    EXTRACT(ISODOW FROM date)::INTEGER AS day_of_week,
    TRIM(TO_CHAR(date, 'Day')) AS day_name,
    EXTRACT(ISODOW FROM date)::INTEGER IN (6, 7) AS is_weekend
FROM calendar;


-- Task 4: Add date primary key
ALTER TABLE analytics.dim_date
ADD CONSTRAINT pk_dim_date PRIMARY KEY (full_date);


-- Task 5: Create daily sales fact table
CREATE TABLE analytics.fact_daily_sales AS
SELECT
    store,
    date,
    dayofweek,
    sales,
    customers,
    open,
    promo,
    stateholiday,
    schoolholiday
FROM staging.stg_train;


-- Task 6: Add fact table primary key
ALTER TABLE analytics.fact_daily_sales
ADD CONSTRAINT pk_fact_daily_sales
PRIMARY KEY (store, date);


-- Task 7: Add foreign keys
ALTER TABLE analytics.fact_daily_sales
ADD CONSTRAINT fk_fact_store
FOREIGN KEY (store)
REFERENCES analytics.dim_store (store);

ALTER TABLE analytics.fact_daily_sales
ADD CONSTRAINT fk_fact_date
FOREIGN KEY (date)
REFERENCES analytics.dim_date (full_date);


-- Task 8: Create analytical indexes
CREATE INDEX idx_fact_daily_sales_date
ON analytics.fact_daily_sales (date);

CREATE INDEX idx_fact_daily_sales_store
ON analytics.fact_daily_sales (store);

CREATE INDEX idx_fact_daily_sales_promo
ON analytics.fact_daily_sales (promo);


-- Task 9: Validate table row counts
SELECT 'dim_store' AS table_name, COUNT(*) AS total_rows
FROM analytics.dim_store
UNION ALL
SELECT 'dim_date', COUNT(*)
FROM analytics.dim_date
UNION ALL
SELECT 'fact_daily_sales', COUNT(*)
FROM analytics.fact_daily_sales;


-- Task 10: Validate fact table uniqueness
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT (store, date)) AS unique_store_dates
FROM analytics.fact_daily_sales;


-- Task 11: Validate dimension relationships
SELECT
    COUNT(*) FILTER (WHERE s.store IS NULL) AS unmatched_stores,
    COUNT(*) FILTER (WHERE d.full_date IS NULL) AS unmatched_dates
FROM analytics.fact_daily_sales f
LEFT JOIN analytics.dim_store s
    ON f.store = s.store
LEFT JOIN analytics.dim_date d
    ON f.date = d.full_date;


-- Task 12: Validate sales measures
SELECT
    COUNT(*) AS total_records,
    SUM(sales) AS total_sales,
    ROUND(AVG(sales), 2) AS average_sales,
    SUM(customers) AS total_customers,
    ROUND(AVG(customers), 2) AS average_customers
FROM analytics.fact_daily_sales;


-- Task 13: Create store performance view
CREATE OR REPLACE VIEW analytics.vw_store_performance AS
SELECT
    s.store,
    s.storetype,
    s.assortment,
    s.competitiondistance,
    s.promo2,
    COUNT(*) AS total_records,
    SUM(f.sales) AS total_sales,
    ROUND(AVG(f.sales), 2) AS average_daily_sales,
    SUM(f.customers) AS total_customers
FROM analytics.fact_daily_sales f
INNER JOIN analytics.dim_store s
    ON f.store = s.store
GROUP BY
    s.store,
    s.storetype,
    s.assortment,
    s.competitiondistance,
    s.promo2;


-- Task 14: Create monthly sales view
CREATE OR REPLACE VIEW analytics.vw_monthly_sales AS
SELECT
    d.year,
    d.month,
    d.month_name,
    COUNT(*) AS total_records,
    SUM(f.sales) AS total_sales,
    ROUND(AVG(f.sales), 2) AS average_sales,
    SUM(f.customers) AS total_customers
FROM analytics.fact_daily_sales f
INNER JOIN analytics.dim_date d
    ON f.date = d.full_date
WHERE f.open = 1
GROUP BY
    d.year,
    d.month,
    d.month_name;


-- Task 15: Create promotion performance view
CREATE OR REPLACE VIEW analytics.vw_promotion_performance AS
SELECT
    promo,
    COUNT(*) AS total_records,
    ROUND(AVG(sales), 2) AS average_sales,
    ROUND(AVG(customers), 2) AS average_customers,
    SUM(sales) AS total_sales
FROM analytics.fact_daily_sales
WHERE open = 1
GROUP BY promo;


-- Task 16: Validate analytical views
SELECT *
FROM analytics.vw_store_performance
ORDER BY total_sales DESC
LIMIT 10;

SELECT *
FROM analytics.vw_monthly_sales
ORDER BY year, month;

SELECT *
FROM analytics.vw_promotion_performance
ORDER BY promo;
