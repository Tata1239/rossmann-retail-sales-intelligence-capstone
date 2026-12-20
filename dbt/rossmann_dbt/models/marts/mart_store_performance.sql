-- Create store performance summary
SELECT
    f.store,
    f.storetype,
    f.assortment,
    COUNT(*) AS open_days,
    SUM(f.sales) AS total_sales,
    ROUND(AVG(f.sales), 2) AS average_sales,
    SUM(f.customers) AS total_customers,
    ROUND(AVG(f.customers), 2) AS average_customers
FROM {{ ref('fct_daily_sales') }} AS f
WHERE f.open = 1
GROUP BY
    f.store,
    f.storetype,
    f.assortment