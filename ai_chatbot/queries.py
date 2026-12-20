
SQL_QUERIES = {

    # Overall business summary
    "summary": """
        SELECT
            COUNT(*) AS total_records,
            COUNT(DISTINCT store) AS total_stores,
            SUM(CAST(sales AS BIGINT)) AS total_sales,
            SUM(CAST(customers AS BIGINT)) AS total_customers,
            AVG(
                CASE
                    WHEN [open] = 1
                    THEN CAST(sales AS FLOAT)
                END
            ) AS average_sales_per_open_day
        FROM analytics.fct_daily_sales
    """,

    # Top 10 stores by sales
    "top_stores": """
        SELECT TOP 10
            store,
            SUM(CAST(sales AS BIGINT)) AS total_sales,
            SUM(CAST(customers AS BIGINT)) AS total_customers,
            COUNT(*) AS open_days
        FROM analytics.fct_daily_sales
        WHERE [open] = 1
        GROUP BY store
        ORDER BY total_sales DESC
    """,

    # Monthly sales trends
    "monthly_sales": """
        SELECT
            DATEFROMPARTS(YEAR([date]), MONTH([date]), 1) AS sales_month,
            SUM(CAST(sales AS BIGINT)) AS total_sales,
            AVG(CAST(sales AS FLOAT)) AS average_sales
        FROM analytics.fct_daily_sales
        WHERE [open] = 1
        GROUP BY
            DATEFROMPARTS(YEAR([date]), MONTH([date]), 1)
        ORDER BY sales_month
    """,

    # Promotional versus non-promotional sales
    "promotion": """
        SELECT
            promo,
            COUNT(*) AS records,
            SUM(CAST(sales AS BIGINT)) AS total_sales,
            AVG(CAST(sales AS FLOAT)) AS average_sales,
            AVG(CAST(customers AS FLOAT)) AS average_customers
        FROM analytics.fct_daily_sales
        WHERE [open] = 1
        GROUP BY promo
        ORDER BY promo
    """,

    # Store type performance
    "store_type": """
        SELECT
            storetype,
            COUNT(DISTINCT store) AS total_stores,
            SUM(CAST(sales AS BIGINT)) AS total_sales,
            AVG(CAST(sales AS FLOAT)) AS average_sales
        FROM analytics.fct_daily_sales
        WHERE [open] = 1
        GROUP BY storetype
        ORDER BY total_sales DESC
    """,

    # State and school holiday performance
    "holiday": """
        SELECT
            stateholiday,
            schoolholiday,
            COUNT(*) AS records,
            SUM(CAST(sales AS BIGINT)) AS total_sales,
            AVG(CAST(sales AS FLOAT)) AS average_sales
        FROM analytics.fct_daily_sales
        WHERE [open] = 1
        GROUP BY stateholiday, schoolholiday
        ORDER BY stateholiday, schoolholiday
    """,

    # Negative sales records
    "negative_sales": """
        SELECT
            COUNT(*) AS negative_sales_records,
            COUNT(DISTINCT store) AS affected_stores,
            SUM(CAST(sales AS FLOAT)) AS total_negative_sales,
            MIN(CAST(sales AS FLOAT)) AS lowest_sales_value
        FROM analytics.fct_daily_sales
        WHERE sales < 0
    """,

    # Stores with zero sales
    "zero_sales": """
        SELECT TOP 20
            store,
            [open] AS store_open_status,
            COUNT(*) AS zero_sales_records,
            MIN([date]) AS first_zero_sales_date,
            MAX([date]) AS last_zero_sales_date
        FROM analytics.fct_daily_sales
        WHERE sales = 0
        GROUP BY store, [open]
        ORDER BY zero_sales_records DESC
    """,

    # Closed store records
    "closed_stores": """
        SELECT TOP 20
            store,
            COUNT(*) AS closed_records,
            MIN([date]) AS first_closed_date,
            MAX([date]) AS last_closed_date,
            SUM(CAST(sales AS FLOAT)) AS sales_during_closed_records
        FROM analytics.fct_daily_sales
        WHERE [open] = 0
        GROUP BY store
        ORDER BY closed_records DESC
    """,

    # Customer performance by day of week
    "customer_analysis": """
        SELECT
            dayofweek,
            COUNT(*) AS records,
            SUM(CAST(customers AS BIGINT)) AS total_customers,
            AVG(CAST(customers AS FLOAT)) AS average_customers,
            AVG(CAST(sales AS FLOAT)) AS average_sales
        FROM analytics.fct_daily_sales
        WHERE [open] = 1
        GROUP BY dayofweek
        ORDER BY dayofweek
    """,

    # Sales performance by day of week
    "weekday_sales": """
        SELECT
            dayofweek,
            COUNT(*) AS records,
            SUM(CAST(sales AS BIGINT)) AS total_sales,
            AVG(CAST(sales AS FLOAT)) AS average_sales,
            AVG(CAST(customers AS FLOAT)) AS average_customers
        FROM analytics.fct_daily_sales
        WHERE [open] = 1
        GROUP BY dayofweek
        ORDER BY dayofweek
    """,

    # Potential missing store/date combinations
    "missing_records": """
        WITH stores AS (
            SELECT DISTINCT store
            FROM analytics.fct_daily_sales
        ),
        dates AS (
            SELECT DISTINCT [date]
            FROM analytics.fct_daily_sales
        ),
        expected_combinations AS (
            SELECT
                s.store,
                d.[date]
            FROM stores s
            CROSS JOIN dates d
        )
        SELECT
            COUNT(*) AS expected_store_date_records,
            COUNT(f.store) AS existing_records,
            SUM(
                CASE
                    WHEN f.store IS NULL THEN 1
                    ELSE 0
                END
            ) AS potentially_missing_records
        FROM expected_combinations e
        LEFT JOIN analytics.fct_daily_sales f
            ON e.store = f.store
            AND e.[date] = f.[date]
    """
}
