--> ## creating schema for raw data , cleaning and staging,analize ready
--CREATE SCHEMA IF NOT EXISTS RAW;
--CREATE SCHEMA IF NOT EXISTS STAGING;
--CREATE SCHEMA IF NOT EXISTS ANALYTICS;

--=== ## checking schema
/* 
SELECT
    schema_name
FROM information_schema.schemata
WHERE schema_name IN (
    'raw',
    'staging',
    'analytics'
)
ORDER BY schema_name; */


-- -- ==========================================
-- -- ROSSMANN RETAIL CAPSTONE
-- -- PHASE 2: RAW TABLE CREATION
-- -- ==========================================

-- -- Historical sales table
-- CREATE TABLE raw.train (
--     Store INTEGER,
--     DayOfWeek SMALLINT,
--     Date DATE,
--     Sales INTEGER,
--     Customers INTEGER,
--     Open SMALLINT,
--     Promo SMALLINT,
--     StateHoliday VARCHAR(5),
--     SchoolHoliday SMALLINT
-- );


-- -- Test sales table
-- CREATE TABLE raw.test (
--     Id INTEGER,
--     Store INTEGER,
--     DayOfWeek SMALLINT,
--     Date DATE,
--     Open SMALLINT,
--     Promo SMALLINT,
--     StateHoliday VARCHAR(5),
--     SchoolHoliday SMALLINT
-- );


-- -- Store information table
-- CREATE TABLE raw.store (
--     Store INTEGER,
--     StoreType VARCHAR(5),
--     Assortment VARCHAR(5),
--     CompetitionDistance INTEGER,
--     CompetitionOpenSinceMonth SMALLINT,
--     CompetitionOpenSinceYear SMALLINT,
--     Promo2 SMALLINT,
--     Promo2SinceWeek SMALLINT,
--     Promo2SinceYear SMALLINT,
--     PromoInterval VARCHAR(50)
-- );


-- -- Submission format table
-- CREATE TABLE raw.sample_submission (
--     Id INTEGER,
--     Sales NUMERIC(12,2)
-- );


-- Verify raw tables created in our project

SELECT
    table_schema,
    table_name
FROM information_schema.tables
WHERE table_schema = 'raw'
  AND table_type = 'BASE TABLE'
ORDER BY table_name;


-- Check total historical sales records

SELECT
    COUNT(*) AS total_records
FROM raw.train;

SELECT *
FROM raw.train
LIMIT 10;


-- Verify all four imported datasets

SELECT 'train' AS table_name, COUNT(*) AS total_records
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


-- Inspect columns and data types of all raw tables

SELECT
    table_name,
    column_name,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_schema = 'raw'
ORDER BY
    table_name,
    ordinal_position;

-- ==========================================
-- MISSING VALUE CHECKS
-- ==========================================

-- 1. Train table

SELECT
    COUNT(*) FILTER (WHERE store IS NULL) AS missing_store,
    COUNT(*) FILTER (WHERE date IS NULL) AS missing_date,
    COUNT(*) FILTER (WHERE sales IS NULL) AS missing_sales,
    COUNT(*) FILTER (WHERE customers IS NULL) AS missing_customers,
    COUNT(*) FILTER (WHERE open IS NULL) AS missing_open,
    COUNT(*) FILTER (WHERE promo IS NULL) AS missing_promo,
    COUNT(*) FILTER (WHERE stateholiday IS NULL) AS missing_stateholiday,
    COUNT(*) FILTER (WHERE schoolholiday IS NULL) AS missing_schoolholiday
FROM raw.train;


-- 2. Test table

SELECT
    COUNT(*) FILTER (WHERE id IS NULL) AS missing_id,
    COUNT(*) FILTER (WHERE store IS NULL) AS missing_store,
    COUNT(*) FILTER (WHERE date IS NULL) AS missing_date,
    COUNT(*) FILTER (WHERE open IS NULL) AS missing_open
FROM raw.test;


-- 3. Store table

SELECT
    COUNT(*) FILTER (WHERE store IS NULL) AS missing_store,
    COUNT(*) FILTER (WHERE storetype IS NULL) AS missing_storetype,
    COUNT(*) FILTER (WHERE assortment IS NULL) AS missing_assortment,
    COUNT(*) FILTER (WHERE competitiondistance IS NULL) AS missing_competitiondistance,
    COUNT(*) FILTER (WHERE competitionopensincemonth IS NULL) AS missing_competitionmonth,
    COUNT(*) FILTER (WHERE competitionopensinceyear IS NULL) AS missing_competitionyear,
    COUNT(*) FILTER (WHERE promo2 IS NULL) AS missing_promo2,
    COUNT(*) FILTER (WHERE promo2sinceweek IS NULL) AS missing_promo2week,
    COUNT(*) FILTER (WHERE promo2sinceyear IS NULL) AS missing_promo2year,
    COUNT(*) FILTER (WHERE promointerval IS NULL) AS missing_promointerval
FROM raw.store;


-- 4. Sample submission table

SELECT
    COUNT(*) FILTER (WHERE id IS NULL) AS missing_id,
    COUNT(*) FILTER (WHERE sales IS NULL) AS missing_sales
FROM raw.sample_submission;

-- Find duplicate store and date combinations

SELECT
    store,
    date,
    COUNT(*) AS duplicate_count
FROM raw.train
GROUP BY store, date
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;

-- Check duplicate store and date combinations

SELECT
    store,
    date,
    COUNT(*) AS duplicate_count
FROM raw.test
GROUP BY store, date
HAVING COUNT(*) > 1;



-- Check whether store identifiers are duplicated

SELECT
    store,
    COUNT(*) AS record_count
FROM raw.store
GROUP BY store
HAVING COUNT(*) > 1;

-- Historical sales date range

SELECT
    MIN(date) AS first_sales_date,
    MAX(date) AS last_sales_date,
    COUNT(DISTINCT date) AS total_distinct_dates
FROM raw.train;


-- Test data date range

SELECT
    MIN(date) AS first_test_date,
    MAX(date) AS last_test_date,
    COUNT(DISTINCT date) AS total_distinct_dates
FROM raw.test;






SELECT
    COUNT(*) FILTER (WHERE store IS NULL) AS missing_store,
    COUNT(*) FILTER (WHERE date IS NULL) AS missing_date,
    COUNT(*) FILTER (WHERE sales IS NULL) AS missing_sales,
    COUNT(*) FILTER (WHERE customers IS NULL) AS missing_customers,
    COUNT(*) FILTER (WHERE open IS NULL) AS missing_open,
    COUNT(*) FILTER (WHERE promo IS NULL) AS missing_promo,
    COUNT(*) FILTER (WHERE stateholiday IS NULL) AS missing_stateholiday,
    COUNT(*) FILTER (WHERE schoolholiday IS NULL) AS missing_schoolholiday
FROM raw.train;

SELECT
    COUNT(*) FILTER (WHERE store IS NULL) AS missing_store,
    COUNT(*) FILTER (WHERE storetype IS NULL) AS missing_storetype,
    COUNT(*) FILTER (WHERE assortment IS NULL) AS missing_assortment,
    COUNT(*) FILTER (WHERE competitiondistance IS NULL) AS missing_competitiondistance,
    COUNT(*) FILTER (WHERE competitionopensincemonth IS NULL) AS missing_competitionmonth,
    COUNT(*) FILTER (WHERE competitionopensinceyear IS NULL) AS missing_competitionyear,
    COUNT(*) FILTER (WHERE promo2 IS NULL) AS missing_promo2,
    COUNT(*) FILTER (WHERE promo2sinceweek IS NULL) AS missing_promo2week,
    COUNT(*) FILTER (WHERE promo2sinceyear IS NULL) AS missing_promo2year,
    COUNT(*) FILTER (WHERE promointerval IS NULL) AS missing_promointerval
FROM raw.store;

SELECT
    COUNT(*) FILTER (WHERE store IS NULL) AS missing_store,
    COUNT(*) FILTER (WHERE date IS NULL) AS missing_date,
    COUNT(*) FILTER (WHERE sales IS NULL) AS missing_sales,
    COUNT(*) FILTER (WHERE customers IS NULL) AS missing_customers,
    COUNT(*) FILTER (WHERE open IS NULL) AS missing_open,
    COUNT(*) FILTER (WHERE promo IS NULL) AS missing_promo,
    COUNT(*) FILTER (WHERE stateholiday IS NULL) AS missing_stateholiday,
    COUNT(*) FILTER (WHERE schoolholiday IS NULL) AS missing_schoolholiday
FROM raw.train;


/* =====================================================
   TASK 16: SALES AND CUSTOMER VALIDATION
--  Identify invalid sales/customer values and
   check consistency with store opening status.
   ===================================================== */

SELECT
    -- Check for negative sales values
    COUNT(*) FILTER (WHERE sales < 0) AS negative_sales,

    -- Check for negative customer counts
    COUNT(*) FILTER (WHERE customers < 0) AS negative_customers,

    -- Stores marked closed but having sales
    COUNT(*) FILTER (WHERE open = 0 AND sales > 0) AS closed_with_sales,

    -- Stores marked closed but having customers
    COUNT(*) FILTER (WHERE open = 0 AND customers > 0) AS closed_with_customers,

    -- Stores marked open but reporting zero sales
    COUNT(*) FILTER (WHERE open = 1 AND sales = 0) AS open_with_zero_sales

FROM raw.train;


/* =====================================================
   TASK 17A: STATE HOLIDAY CATEGORY VALIDATION
--  Identify the different holiday categories
   and count their occurrences.
   ===================================================== */

SELECT
    stateholiday,
    COUNT(*) AS record_count
FROM raw.train
GROUP BY stateholiday
ORDER BY stateholiday;

/* =====================================================
   TASK 17B: STORE TYPE AND ASSORTMENT VALIDATION
---  Identify combinations of store types and
   assortment categories.
   ===================================================== */

SELECT
    storetype,
    assortment,
    COUNT(*) AS store_count
FROM raw.store
GROUP BY storetype, assortment
ORDER BY storetype, assortment;



/* =====================================================
   TASK 18: BINARY FLAG VALIDATION
--: Check the distinct values and record counts
   for opening, promotion and school holiday flags.
   Expected values: 0 and 1.
   ===================================================== */

-- Check Open values
SELECT
    'train_open' AS column_name,
    open AS column_value,
    COUNT(*) AS record_count
FROM raw.train
GROUP BY open

UNION ALL

-- Check Promo values
SELECT
    'train_promo',
    promo,
    COUNT(*)
FROM raw.train
GROUP BY promo

UNION ALL

-- Check SchoolHoliday values
SELECT
    'train_schoolholiday',
    schoolholiday,
    COUNT(*)
FROM raw.train
GROUP BY schoolholiday

ORDER BY column_name, column_value;

/* =====================================================
   TASK 19: TRAIN-TO-STORE RELATIONSHIP VALIDATION
--   Find train records whose store ID does not
   exist in the store reference table.
   ===================================================== */

SELECT
    COUNT(*) AS unmatched_train_records
FROM raw.train AS t
LEFT JOIN raw.store AS s
    ON t.store = s.store
WHERE s.store IS NULL;

/* =====================================================
   TASK 20: TEST-TO-STORE RELATIONSHIP VALIDATION
--  Find test records whose store ID does not
   exist in the store reference table.

   ===================================================== */

SELECT
    COUNT(*) AS unmatched_test_records
FROM raw.test AS t
LEFT JOIN raw.store AS s
    ON t.store = s.store
WHERE s.store IS NULL;

/* =====================================================
   TASK 21A: TEST ID UNIQUENESS
--  Identify duplicate IDs in the test table.
   ===================================================== */

SELECT
    COUNT(*) AS duplicate_id_groups
FROM (
    SELECT id
    FROM raw.test
    GROUP BY id
    HAVING COUNT(*) > 1
) AS duplicates;

/* =====================================================
   TASK 21B: TRAIN AND TEST DATE OVERLAP
--  Check whether any dates appear in both
   training and test datasets.
   ===================================================== */

SELECT
    COUNT(DISTINCT t.date) AS overlapping_dates
FROM raw.train AS t
INNER JOIN raw.test AS te
    ON t.date = te.date;







