-- Create daily sales fact table
SELECT
    store,
    date,
    dayofweek,
    sales,
    customers,
    open,
    promo,
    stateholiday,
    schoolholiday,
    storetype,
    assortment,
    competitiondistance,
    promo2,
    promointerval
FROM {{ ref('int_daily_sales_enriched') }}