--> PHASE - 4 

-- Check project schemas
SELECT schema_name
FROM information_schema.schemata
WHERE schema_name IN ('raw', 'staging', 'analytics')
ORDER BY schema_name;

-- Inspect raw table columns
SELECT
    table_name,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'raw'
ORDER BY table_name, ordinal_position;

-- Create standardized training data view
CREATE OR REPLACE VIEW staging.stg_train AS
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
FROM raw.train;


-- Create standardized test data view
CREATE OR REPLACE VIEW staging.stg_test AS
SELECT
    id,
    store,
    dayofweek,
    date,
    open,
    promo,
    stateholiday,
    schoolholiday,
    CASE
        WHEN open IS NULL THEN 1
        ELSE 0
    END AS open_missing_flag
FROM raw.test;

-- Create standardized store reference view
CREATE OR REPLACE VIEW staging.stg_store AS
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
    CASE
        WHEN competitiondistance IS NULL THEN 1
        ELSE 0
    END AS competition_distance_missing_flag,
    CASE
        WHEN promo2 = 1 THEN 1
        ELSE 0
    END AS promo2_participant_flag
FROM raw.store;


-- Create standardized sample submission view
CREATE OR REPLACE VIEW staging.stg_sample_submission AS
SELECT
    id,
    sales
FROM raw.sample_submission;

-- List staging views
SELECT
    table_name,
    table_type
FROM information_schema.tables
WHERE table_schema = 'staging'
ORDER BY table_name;


-- Compare raw and staging row counts
SELECT 'train' AS table_name,
       (SELECT COUNT(*) FROM raw.train) AS raw_rows,
       (SELECT COUNT(*) FROM staging.stg_train) AS staging_rows

UNION ALL

SELECT 'test',
       (SELECT COUNT(*) FROM raw.test),
       (SELECT COUNT(*) FROM staging.stg_test)

UNION ALL

SELECT 'store',
       (SELECT COUNT(*) FROM raw.store),
       (SELECT COUNT(*) FROM staging.stg_store)

UNION ALL

SELECT 'sample_submission',
       (SELECT COUNT(*) FROM raw.sample_submission),
       (SELECT COUNT(*) FROM staging.stg_sample_submission);

-- Validate training view
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT (store, date)) AS unique_store_dates,
    COUNT(*) FILTER (WHERE sales IS NULL) AS missing_sales,
    COUNT(*) FILTER (WHERE customers IS NULL) AS missing_customers,
    COUNT(*) FILTER (WHERE store IS NULL) AS missing_store
FROM staging.stg_train;

-- Validate test view
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT id) AS unique_ids,
    COUNT(*) FILTER (WHERE open IS NULL) AS missing_open,
    COUNT(*) FILTER (WHERE open_missing_flag = 1) AS flagged_missing_open
FROM staging.stg_test;

-- Validate store reference view
SELECT
    COUNT(*) AS total_stores,
    COUNT(DISTINCT store) AS unique_stores,
    COUNT(*) FILTER (
        WHERE competition_distance_missing_flag = 1
    ) AS missing_competition_distance,
    COUNT(*) FILTER (
        WHERE promo2_participant_flag = 1
    ) AS promo2_participating_stores
FROM staging.stg_store;


-- Check Promo2 metadata completeness
SELECT
    promo2,
    COUNT(*) AS total_stores,
    COUNT(*) FILTER (
        WHERE promo2sinceweek IS NULL
    ) AS missing_promo_week,
    COUNT(*) FILTER (
        WHERE promo2sinceyear IS NULL
    ) AS missing_promo_year
FROM staging.stg_store
GROUP BY promo2
ORDER BY promo2;

-- Check competition opening metadata
SELECT
    COUNT(*) AS total_stores,
    COUNT(*) FILTER (
        WHERE competitionopensincemonth IS NULL
    ) AS missing_open_month,
    COUNT(*) FILTER (
        WHERE competitionopensinceyear IS NULL
    ) AS missing_open_year,
    COUNT(*) FILTER (
        WHERE (competitionopensincemonth IS NULL)
          <> (competitionopensinceyear IS NULL)
    ) AS incomplete_date_pairs
FROM staging.stg_store;

-- Validate store relationships
SELECT
    'train' AS source_table,
    COUNT(*) AS unmatched_stores
FROM staging.stg_train t
LEFT JOIN staging.stg_store s
    ON t.store = s.store
WHERE s.store IS NULL

UNION ALL

SELECT
    'test',
    COUNT(*)
FROM staging.stg_test t
LEFT JOIN staging.stg_store s
    ON t.store = s.store
WHERE s.store IS NULL;

-- Inspect staging sample records
SELECT * FROM staging.stg_train LIMIT 5;

SELECT * FROM staging.stg_test LIMIT 5;

SELECT * FROM staging.stg_store LIMIT 5;

SELECT * FROM staging.stg_sample_submission LIMIT 5;


-- Confirm raw data row counts
SELECT 'train' AS table_name, COUNT(*) AS total_rows
FROM raw.train

UNION ALL

SELECT 'test', COUNT(*)
FROM raw.test

UNION ALL

SELECT 'store', COUNT(*)
FROM raw.store

UNION ALL

SELECT 'sample_submission', COUNT(*)
FROM raw.sample_submission;
