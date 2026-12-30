/*
 Histogram representing popularity of a name
 */
-- assign baby name
\set baby_name 'Jennifer'
-- assign baby sex, etiher "f" for female or "m" for male
\set baby_sex 'f'

WITH
/* generate cte with decades' values */
  decades_cte AS (
    SELECT generate_series(1880, 2010, 10) AS decade
  ),
/* aggregate data for each decade */
  decade_counts_cte AS (
    SELECT
        ((pbn.birth_year / 10) * 10) AS decade
      , pbn.baby_name
      , pbn.sex
      , SUM(pbn.total_count) AS decade_total_count
    FROM public.popular_baby_names pbn
    WHERE pbn.baby_name = :'baby_name'
      AND pbn.sex = :'baby_sex'
    GROUP BY
        ((pbn.birth_year / 10) * 10)
      , pbn.baby_name
      , pbn.sex
  ),
/* generate histogram values */
  histogram_cte AS (
    SELECT
        dc.decade
      , COALESCE(dcc.baby_name, :'baby_name') AS baby_name
      , COALESCE(dcc.sex, :'baby_sex') AS sex
      , COALESCE(dcc.decade_total_count, 0) AS decade_total_count
      , CASE
          WHEN COALESCE(dcc.decade_total_count, 0) < 100
            THEN 0
          ELSE ROUND(
            LN(dcc.decade_total_count::NUMERIC / 100)
          )::INTEGER
        END AS frequency
    FROM decades_cte dc
    LEFT JOIN decade_counts_cte dcc
      ON dc.decade = dcc.decade
  )
SELECT
    decade
  , decade_total_count
  , REPEAT('*', frequency) AS histogram
FROM histogram_cte
ORDER BY decade;