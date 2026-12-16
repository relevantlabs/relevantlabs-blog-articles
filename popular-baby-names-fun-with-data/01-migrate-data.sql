/*
  Step 1 - Create "master" table in the `public` schema.
*/

/* Drop table (optional) */
-- DROP TABLE IF EXISTS public.popular_baby_names;
/* Create "master" table with additional data constraint checks */
CREATE TABLE IF NOT EXISTS public.popular_baby_names (
  job_id UUID NOT NULL,
  birth_year SMALLINT NOT NULL
    CHECK (birth_year BETWEEN 1880 AND EXTRACT(YEAR FROM CURRENT_DATE)::SMALLINT),
  sex CHARACTER(1) NOT NULL
    CHECK (sex IN ('f','m')),
  baby_name TEXT NOT NULL,
  total_count INTEGER NOT NULL
    CHECK (total_count > 0)
);
/* Prevent duplicate entries */
CREATE UNIQUE INDEX ON public.popular_baby_names
  (birth_year, sex, baby_name);


/*
  Step 2 - Migrate the data from `staging` to the "master" table.
*/

START TRANSACTION;
INSERT INTO public.popular_baby_names
  (job_id, birth_year, sex, baby_name, total_count)
SELECT
    job_id
  , birth_year::SMALLINT
  , sex
  , baby_name
  , total_count::INTEGER
FROM staging.popular_baby_names
WHERE uuid_extract_version(job_id) = 7
AND pg_input_is_valid(birth_year, 'smallint')
AND sex IN ('f','m')
AND pg_input_is_valid(total_count, 'integer')
ON CONFLICT DO NOTHING;
COMMIT;


/*
  Step 3 - Simple validation
 */

WITH 
/* Count entries in the "staging" table */
  staging_table AS (
    SELECT
      job_id
      , count(*) AS num_entries
    FROM
      staging.popular_baby_names
    GROUP BY job_id
  )
/* Count entries in the "master" table */
  , master_table AS (
    SELECT
      job_id
      , count(*) AS num_entries
    FROM
      public.popular_baby_names
    GROUP BY job_id
  )
SELECT
/* Perform the comparison and present the results */
  CASE
    WHEN SUM(staging_table.num_entries) = SUM(master_table.num_entries)
    THEN 'Data in both tables have the same number of entries.'
    ELSE 'There are differences between the data in the staging and master tables.'
  END AS result
FROM
  staging_table
  , master_table
/* Ensure we do not get potential duplicates from the staging table */
WHERE staging_table.job_id = master_table.job_id;