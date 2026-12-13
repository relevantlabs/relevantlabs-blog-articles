-- Assign a start year (i.e. current year)
SELECT date_part('year', now())::INT AS start_year \gset

-- Assign a stop year (100 years after the start year)
SELECT (:start_year + 100)::INT AS stop_year \gset

-- Generate the list
-- Note that the weekday names returned by to_char() depend on the PostgreSQL lc_time configuration parameter.
SELECT                                                  
    lpad(s.y::TEXT, 4, '0') || '-02-29' AS calculated_date
  , to_char(
      (lpad(s.y::TEXT, 4, '0') || '-02-29')::DATE,
      'FMDay'
  ) AS day_of_week
FROM generate_series(:start_year, :stop_year) AS s(y)
WHERE pg_input_is_valid(
  lpad(s.y::TEXT, 4, '0') || '-02-29',
  'date'
);