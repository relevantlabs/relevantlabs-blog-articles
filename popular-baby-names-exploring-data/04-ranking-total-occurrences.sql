/*
 Compare the rankings based on total occurrences
 */
WITH
/* generate cte data with ranking position based on a year */
  ranked_all_baby_names AS (
    SELECT
        RANK() OVER (
          PARTITION BY pbn.birth_year, pbn.sex
          ORDER BY pbn.total_count DESC
        ) AS rank_place
      , pbn.baby_name
      , pbn.sex
      , pbn.birth_year
      , pbn.total_count
    FROM public.popular_baby_names pbn
  ),
/* aggregate ranking position across all years */
  calculated_total_points AS (
    SELECT
        baby_name
      , sex
      , SUM(
          CASE
            WHEN rank_place <= 1000 THEN 1001 - rank_place
            ELSE 0
          END
        ) AS total_rank_points
      , SUM(total_count) AS grand_total_count
    FROM ranked_all_baby_names
    GROUP BY baby_name, sex
  ),
/* calculate final ranking */
  total_points_with_rank AS (
    SELECT
        baby_name
      , sex
      , RANK() OVER (
          PARTITION BY sex
          ORDER BY total_rank_points DESC
        ) AS rank_points
      , total_rank_points
      , RANK() OVER (
          PARTITION BY sex
          ORDER BY grand_total_count DESC
        ) AS rank_count
      , grand_total_count
    FROM calculated_total_points
  )
SELECT
  *
FROM (
  /* Top 5 girl names */
  SELECT
    *
  FROM total_points_with_rank
  WHERE sex = 'f'
  AND rank_count <= 5
  ORDER BY rank_count, baby_name
) AS girls

UNION ALL

SELECT
  *
FROM (
  /* Top 5 boy names */
  SELECT
    *
  FROM total_points_with_rank
  WHERE sex = 'm'
  AND rank_count <= 5
  ORDER BY rank_count, baby_name
) AS boys

ORDER BY sex, rank_count, baby_name;