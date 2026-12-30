/*
  Validation - identify records that are present in the staging table but missing from the master table, as well as records in the master table that are not found in the staging table
 */

WITH
/* records in the staging table that fullfill our validation requirements */
  eligible_staging AS (
    SELECT
      job_id
      , birth_year::SMALLINT AS birth_year
      , sex
      , baby_name      
      , total_count::INTEGER AS total_count
    FROM staging.popular_baby_names
    WHERE uuid_extract_version(job_id) = 7
      AND CASE
            WHEN pg_input_is_valid(birth_year, 'smallint')
            THEN birth_year::SMALLINT >= 1880
             AND birth_year::SMALLINT <= EXTRACT(YEAR FROM CURRENT_DATE)
            ELSE FALSE
          END
      AND sex IN ('f', 'm')
      AND baby_name IS NOT NULL
      AND CASE
            WHEN pg_input_is_valid(total_count, 'integer')
            THEN total_count::INTEGER > 0
            ELSE FALSE
          END
),
/* records that satisfy the migration conditions but are not present in the master table */
  missing_from_master AS (
    SELECT
      job_id
      , birth_year
      , sex
      , baby_name
      , total_count
    FROM eligible_staging
    EXCEPT
    SELECT
      job_id
      , birth_year
      , sex
      , baby_name
      , total_count
    FROM public.popular_baby_names
  ),
/* records in the master table that are not present in the eligible staging data */
  unexpected_in_master AS (
    SELECT
      job_id
      , birth_year
      , sex
      , baby_name
      , total_count
    FROM public.popular_baby_names
    EXCEPT
    SELECT
      job_id
      , birth_year
      , sex
      , baby_name
      , total_count
    FROM eligible_staging
)
SELECT
    'Missing from master' AS result
    , *
FROM missing_from_master

UNION ALL

SELECT
    'Unexpected in master' AS result
    , *
FROM unexpected_in_master

ORDER BY result, job_id, birth_year, sex, baby_name;