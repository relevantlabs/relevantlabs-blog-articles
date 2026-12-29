/* ***
  View number of unique names per gender
*** */
SELECT
  CASE
    WHEN GROUPING(sex) = 1 THEN 'All'
    WHEN sex = 'f' THEN 'Girls'
    WHEN sex = 'm' THEN 'Boys'
  END AS gender
  , COUNT(DISTINCT baby_name) AS distinct_names
  , COUNT(*) AS total_num_records
FROM public.popular_baby_names
GROUP BY ROLLUP (sex)
ORDER BY GROUPING(sex), sex;