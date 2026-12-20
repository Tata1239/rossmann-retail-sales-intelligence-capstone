-- Prepare test data
SELECT
    id,
    store,
    dayofweek,
    date,
    open,
    promo,
    stateholiday,
    schoolholiday,
    open_missing_flag
FROM {{ source('rossmann_staging', 'stg_test') }}