-- Prepare store data
SELECT
    store,
    storetype,
    assortment,
    competitiondistance,
    competitionopensincemonth,
    competitionopensinceyear,
    promo2,
    promo2sinceweek,
    promo2sinceyear,
    promointerval,
    competition_distance_missing_flag,
    promo2_participant_flag
FROM {{ source('rossmann_staging', 'stg_store') }}