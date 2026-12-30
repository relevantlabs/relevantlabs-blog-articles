/*
 Possible influence of people and events on naming trends
 */
SELECT
  current_year.baby_name
  , current_year.sex
  , current_year.birth_year
  , current_year.total_count
  , previous_year.total_count AS previous_count
  , current_year.total_count - previous_year.total_count AS count_change
  , ROUND(
    (
      (current_year.total_count - previous_year.total_count)::NUMERIC
        / NULLIF(previous_year.total_count, 0)
    ) * 100
    , 2
  ) AS pct_change
FROM public.popular_baby_names current_year
JOIN public.popular_baby_names previous_year
/* Match the same name and gender in the preceding calendar year */
  ON (
    previous_year.baby_name = current_year.baby_name
      AND previous_year.sex = current_year.sex
      AND previous_year.birth_year = current_year.birth_year - 1
  )
WHERE previous_year.total_count > 100
ORDER BY
    pct_change DESC
  , current_year.birth_year
  , current_year.baby_name
  , current_year.sex
LIMIT 10;

/*
 Marquita case
 */
WITH
/* generate cte data with ranking position based on a year */
  ranked_all_baby_names AS (
    SELECT
      rank() OVER (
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
  rabn.rank
  , rabn.baby_name
  , rabn.sex
  , rabn.birth_year
  , rabn.total_count
FROM ranked_all_baby_names rabn
WHERE rabn.baby_name = 'Marquita'
ORDER BY rabn.birth_year ASC;