-- Create date dimension
WITH all_dates AS (
    SELECT date FROM {{ ref('stg_train') }}

    UNION

    SELECT date FROM {{ ref('stg_test') }}
),
date_range AS (
    SELECT
        MIN(date) AS min_date,
        MAX(date) AS max_date
    FROM all_dates
),
calendar AS (
    SELECT
        generate_series(
            min_date,
            max_date,
            INTERVAL '1 day'
        )::date AS full_date
    FROM date_range
)
SELECT
    full_date,
    EXTRACT(YEAR FROM full_date)::integer AS year,
    EXTRACT(QUARTER FROM full_date)::integer AS quarter,
    EXTRACT(MONTH FROM full_date)::integer AS month,
    TRIM(TO_CHAR(full_date, 'Month')) AS month_name,
    EXTRACT(WEEK FROM full_date)::integer AS week_of_year,
    EXTRACT(ISODOW FROM full_date)::integer AS day_of_week,
    TRIM(TO_CHAR(full_date, 'Day')) AS day_name,
    EXTRACT(ISODOW FROM full_date) IN (6, 7) AS is_weekend
FROM calendar