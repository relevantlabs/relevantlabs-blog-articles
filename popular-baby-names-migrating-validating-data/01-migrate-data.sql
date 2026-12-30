/*
  Step 1 - Create "master" table in the `public` schema.
*/

/* Drop table (optional) */
-- DROP TABLE IF EXISTS public.popular_baby_names;
/* Create "master" table with additional data constraint checks */
CREATE TABLE IF NOT EXISTS public.popular_baby_names (
  job_id UUID NOT NULL,
  birth_year SMALLINT NOT NULL
    CHECK (birth_year >= 1880),
  sex CHARACTER(1) NOT NULL
    CHECK (sex IN ('f','m')),
  baby_name TEXT NOT NULL,
  total_count INTEGER NOT NULL
    CHECK (total_count > 0)
);
/* Prevent duplicate entries */
CREATE UNIQUE INDEX IF NOT EXISTS popular_baby_names_year_sex_name_idx
  ON public.popular_baby_names (birth_year, sex, baby_name);


/*
  Step 2 - Migrate the data from "staging" to the "master" table.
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
FROM staging.popular_baby_names pbn
WHERE uuid_extract_version(job_id) = 7
AND CASE
      WHEN pg_input_is_valid(birth_year, 'smallint')
      THEN birth_year::SMALLINT >= 1880 
      AND birth_year::SMALLINT <= EXTRACT(YEAR FROM CURRENT_DATE)
      ELSE FALSE
    END
AND sex IN ('f','m')
AND baby_name IS NOT NULL
AND CASE
      WHEN pg_input_is_valid(total_count, 'integer')
      THEN total_count::INTEGER > 0
      ELSE FALSE
    END
ON CONFLICT DO NOTHING;
COMMIT;

-- If the INSERT fails:
--ROLLBACK;