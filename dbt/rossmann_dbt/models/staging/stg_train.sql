---- Prepare training data

SELECT
    store,
    dayofweek,
    date,
    sales,
    customers,
    open,
    promo,
    stateholiday,
    schoolholiday
FROM {{ source('rossmann_staging', 'stg_train') }}