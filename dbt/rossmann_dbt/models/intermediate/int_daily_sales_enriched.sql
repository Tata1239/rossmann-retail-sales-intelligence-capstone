-- Enrich daily sales with store attributes
SELECT
    t.store,
    t.date,
    t.dayofweek,
    t.sales,
    t.customers,
    t.open,
    t.promo,
    t.stateholiday,
    t.schoolholiday,
    s.storetype,
    s.assortment,
    s.competitiondistance,
    s.promo2,
    s.promointerval
FROM {{ ref('stg_train') }} AS t
INNER JOIN {{ ref('stg_store') }} AS s
    ON t.store = s.store
    