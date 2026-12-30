/*
  Simple validation
 */

WITH 
/* Count entries in the staging table */
  staging_table AS (
    SELECT
        job_id
      , COUNT(*) AS num_entries
    FROM staging.popular_baby_names
    GROUP BY job_id
  )
/* Count entries in the master table */
  , master_table AS (
    SELECT
        job_id
      , COUNT(*) AS num_entries
    FROM public.popular_baby_names
    GROUP BY job_id
  )
/* Compare the number of entries for each job */
  , comparison AS (
    SELECT
      COALESCE(s.job_id, m.job_id) AS job_id
      , COALESCE(s.num_entries, 0) AS staging_entries
      , COALESCE(m.num_entries, 0) AS master_entries
      , CASE
          WHEN s.job_id IS NULL THEN 'Missing from staging'
          WHEN m.job_id IS NULL THEN 'Missing from master'
          WHEN s.num_entries = m.num_entries THEN 'OK'
          ELSE 'Different number of entries'
        END AS result
    FROM staging_table s
    FULL OUTER JOIN master_table m
      ON s.job_id = m.job_id
  )
SELECT
  *
FROM comparison
WHERE result != 'OK'
ORDER BY job_id;