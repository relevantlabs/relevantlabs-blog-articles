/*
 Most popular names for social generations
 */
WITH
/* Define the social generations and their year ranges */
generations(gen_name, start_year, end_year) AS (
  VALUES
    ('Lost Generation', 1883, 1900)
  , ('Greatest Generation', 1901, 1927)
  , ('Silent Generation', 1928, 1945)
  , ('Baby Boomers', 1946, 1964)
  , ('Generation X', 1965, 1980)
  , ('Generation Y', 1981, 1996)
  , ('Generation Z', 1997, 2012)
  , ('Generation Alpha', 2013, 2025)
),
/* Rank names separately for each birth year and gender */
ranked_all_baby_names AS (
  SELECT
      g.gen_name
    , RANK() OVER (
        PARTITION BY pbn.birth_year, pbn.sex
        ORDER BY pbn.total_count DESC
      ) AS rank_place
    , pbn.baby_name
    , pbn.sex
    , pbn.total_count
  FROM public.popular_baby_names pbn
  INNER JOIN generations g
    ON pbn.birth_year BETWEEN g.start_year AND g.end_year
),
/* Calculate ranking points and total occurrences per generation */
ranked_generation_baby_names AS (
  SELECT
      rabn.gen_name
    , rabn.baby_name
    , rabn.sex
    , SUM(
        CASE
          WHEN rabn.rank_place <= 1000
          THEN 1001 - rabn.rank_place
          ELSE 0
        END
      ) AS rank_points
    , SUM(rabn.total_count) AS gen_total_count
  FROM ranked_all_baby_names rabn
  GROUP BY rabn.gen_name, rabn.baby_name, rabn.sex
),
/* Rank names within each generation and gender */
generation_rankings AS (
  SELECT
      rgn.gen_name
    , rgn.baby_name
    , rgn.sex
    , DENSE_RANK() OVER (
        PARTITION BY rgn.gen_name, rgn.sex
        ORDER BY rgn.rank_points DESC
      ) AS gen_rank_points
    , rgn.rank_points
    , DENSE_RANK() OVER (
        PARTITION BY rgn.gen_name, rgn.sex
        ORDER BY rgn.gen_total_count DESC
      ) AS gen_rank_count
    , rgn.gen_total_count
  FROM ranked_generation_baby_names rgn
)
/* Display the top 3 names for each generation and gender */
SELECT
    gr.gen_name
  , gr.baby_name
  , CASE
      WHEN gr.sex = 'f' THEN 'Girl'
      WHEN gr.sex = 'm' THEN 'Boy'
    END AS gender
  , gr.gen_rank_points
  , gr.rank_points
  , gr.gen_rank_count
  , gr.gen_total_count
FROM generation_rankings gr
WHERE gr.gen_rank_points <= 3
ORDER BY gr.gen_name, gr.sex, gr.gen_rank_points, gr.baby_name;
/*
 display the top three names based on total occurrences, rather than ranking points:

WHERE gr.gen_rank_count <= 3
ORDER BY gr.gen_name, gr.sex, gr.gen_rank_count, gr.baby_name;
*/