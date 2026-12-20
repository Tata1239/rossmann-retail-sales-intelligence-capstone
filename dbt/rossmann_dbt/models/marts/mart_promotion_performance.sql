-- Create promotion performance summary
SELECT
    promo,
    COUNT(*) AS total_records,
    SUM(sales) AS total_sales,
    ROUND(AVG(sales), 2) AS average_sales,
    ROUND(AVG(customers), 2) AS average_customers
FROM {{ ref('fct_daily_sales') }}
WHERE open = 1
GROUP BY promo