-- Create monthly sales summary
SELECT
    d.year,
    d.month,
    d.month_name,
    COUNT(*) AS total_records,
    SUM(f.sales) AS total_sales,
    ROUND(AVG(f.sales), 2) AS average_sales,
    SUM(f.customers) AS total_customers
FROM {{ ref('fct_daily_sales') }} AS f
INNER JOIN {{ ref('dim_date') }} AS d
    ON f.date = d.full_date
WHERE f.open = 1
GROUP BY
    d.year,
    d.month,
    d.month_name