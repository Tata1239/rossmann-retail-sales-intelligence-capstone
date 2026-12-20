-- Prepare sample submission data

SELECT  id, sales
FROM {{ source('rossmann_staging', 'stg_sample_submission') }}