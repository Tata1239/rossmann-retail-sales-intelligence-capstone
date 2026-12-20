-->   PHASE _ 3

-- Overall sales performance

SELECT
    COUNT(*) AS total_records,
    SUM(sales) AS total_sales,
    ROUND(AVG(sales), 2) AS average_sales,
    MIN(sales) AS minimum_sales,
    MAX(sales) AS maximum_sales,
    SUM(customers) AS total_customers,
    ROUND(AVG(customers), 2) AS average_customers
FROM raw.train

-- Sales performance by store

SELECT
    store,
    COUNT(*) AS total_days,
    SUM(sales) AS total_sales,
    ROUND(AVG(sales), 2) AS average_daily_sales,
    SUM(customers) AS total_customers
FROM raw.train
GROUP BY store
ORDER BY total_sales DESC


-- Top 10 stores by total sales

SELECT
    store,
    SUM(sales) AS total_sales,
    ROUND(AVG(sales), 2) AS average_daily_sales,
    SUM(customers) AS total_customers
FROM raw.train
GROUP BY store
ORDER BY total_sales DESC
LIMIT 10

-- Bottom 10 stores by total sales

SELECT
    store,
    SUM(sales) AS total_sales,
    ROUND(AVG(sales), 2) AS average_daily_sales,
    SUM(customers) AS total_customers
FROM raw.train
GROUP BY store
ORDER BY total_sales ASC
LIMIT 10

-- Sales performance by day of the week

SELECT
    dayofweek,
    COUNT(*) AS total_records,
    ROUND(AVG(sales), 2) AS average_sales,
    ROUND(AVG(customers), 2) AS average_customers
FROM raw.train
WHERE open = 1
GROUP BY dayofweek
ORDER BY dayofweek

-- Sales comparison between promotion and non-promotion days

SELECT
    promo,
    COUNT(*) AS total_records,
    ROUND(AVG(sales), 2) AS average_sales,
    ROUND(AVG(customers), 2) AS average_customers,
    SUM(sales) AS total_sales
FROM raw.train
WHERE open = 1
GROUP BY promo
ORDER BY promo


-- Sales performance by state holiday category

SELECT
    stateholiday,
    COUNT(*) AS total_records,
    ROUND(AVG(sales), 2) AS average_sales,
    ROUND(AVG(customers), 2) AS average_customers
FROM raw.train
WHERE open = 1
GROUP BY stateholiday
ORDER BY stateholiday

-- Sales comparison during school holidays

SELECT
    schoolholiday,
    COUNT(*) AS total_records,
    ROUND(AVG(sales), 2) AS average_sales,
    ROUND(AVG(customers), 2) AS average_customers
FROM raw.train
WHERE open = 1
GROUP BY schoolholiday
ORDER BY schoolholiday

-- Sales performance by store type

SELECT
    s.storetype,
    COUNT(DISTINCT t.store) AS total_stores,
    COUNT(*) AS total_records,
    ROUND(AVG(t.sales), 2) AS average_sales,
    SUM(t.sales) AS total_sales
FROM raw.train AS t
INNER JOIN raw.store AS s
    ON t.store = s.store
WHERE t.open = 1
GROUP BY s.storetype
ORDER BY total_sales DESC

-- Sales performance by assortment type

SELECT
    s.assortment,
    COUNT(DISTINCT t.store) AS total_stores,
    ROUND(AVG(t.sales), 2) AS average_sales,
    SUM(t.sales) AS total_sales
FROM raw.train AS t
INNER JOIN raw.store AS s
    ON t.store = s.store
WHERE t.open = 1
GROUP BY s.assortment
ORDER BY total_sales DESC

-- Sales performance by competition distance group

SELECT
    CASE
        WHEN s.competitiondistance IS NULL THEN 'Unknown'
        WHEN s.competitiondistance < 1000 THEN 'Below 1 KM'
        WHEN s.competitiondistance < 5000 THEN '1-5 KM'
        WHEN s.competitiondistance < 10000 THEN '5-10 KM'
        ELSE 'Above 10 KM'
    END AS competition_distance_group,
    COUNT(DISTINCT t.store) AS total_stores,
    ROUND(AVG(t.sales), 2) AS average_sales
FROM raw.train AS t
INNER JOIN raw.store AS s
    ON t.store = s.store
WHERE t.open = 1
GROUP BY 1
ORDER BY 1


-- Sales performance by Promo2 participation

SELECT
    s.promo2,
    COUNT(DISTINCT t.store) AS total_stores,
    ROUND(AVG(t.sales), 2) AS average_sales,
    SUM(t.sales) AS total_sales
FROM raw.train AS t
INNER JOIN raw.store AS s
    ON t.store = s.store
WHERE t.open = 1
GROUP BY s.promo2
ORDER BY s.promo2

-- Monthly sales trends

SELECT
    DATE_TRUNC('month', date)::DATE AS sales_month,
    COUNT(*) AS total_records,
    SUM(sales) AS total_sales,
    ROUND(AVG(sales), 2) AS average_sales,
    SUM(customers) AS total_customers
FROM raw.train
WHERE open = 1
GROUP BY DATE_TRUNC('month', date)
ORDER BY sales_month

-- Yearly sales trends

SELECT
    EXTRACT(YEAR FROM date)::INTEGER AS sales_year,
    SUM(sales) AS total_sales,
    ROUND(AVG(sales), 2) AS average_sales,
    SUM(customers) AS total_customers
FROM raw.train
WHERE open = 1
GROUP BY EXTRACT(YEAR FROM date)
ORDER BY sales_year

-- Daily sales trends

SELECT
    date,
    SUM(sales) AS total_sales,
    ROUND(AVG(sales), 2) AS average_sales,
    SUM(customers) AS total_customers
FROM raw.train
WHERE open = 1
GROUP BY date
ORDER BY date

-- Relationship between customer count and sales

SELECT
    ROUND(AVG(customers), 2) AS average_customers,
    ROUND(AVG(sales), 2) AS average_sales,
    ROUND(
        CORR(customers::NUMERIC, sales::NUMERIC)::NUMERIC,
        4
    ) AS customer_sales_correlation
FROM raw.train
WHERE open = 1

-- Average sales per customer

SELECT
    ROUND(AVG(sales::NUMERIC / NULLIF(customers, 0)), 2)
        AS average_sales_per_customer,
    ROUND(
        SUM(sales)::NUMERIC / NULLIF(SUM(customers), 0),
        2
    ) AS overall_sales_per_customer
FROM raw.train
WHERE open = 1;

