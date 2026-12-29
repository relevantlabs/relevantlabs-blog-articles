/* 
  Recreate the Rank column
 */
WITH
/* generate cte data with ranking values */ 
  ranked_names AS (
  SELECT
      RANK() OVER (
        PARTITION BY birth_year, sex
        ORDER BY total_count DESC
      ) AS rank
    , baby_name
    , sex
    , total_count
    , birth_year
  FROM public.popular_baby_names
  WHERE birth_year = 1880
)
SELECT *
FROM ranked_names
WHERE rank <= 10
ORDER BY sex, rank, baby_name;

/* Validating duplicates with 2025 values from the original dataset */
WITH
/* generate cte data with row number and rank values */
  ranked_all_baby_names AS (
    SELECT
      row_number() OVER (
        PARTITION BY birth_year, sex
        ORDER BY total_count DESC, baby_name ASC
      ) AS row_number
      , rank() OVER (
        PARTITION BY birth_year, sex
        ORDER BY total_count DESC
      ) AS rank
      , baby_name
      , sex
      , total_count
      , birth_year
    FROM public.popular_baby_names
  )
SELECT
  *
FROM ranked_all_baby_names
WHERE birth_year = 2025
AND row_number >= 417
AND row_number <= 421
ORDER BY sex, row_number;