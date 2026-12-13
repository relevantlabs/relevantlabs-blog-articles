/* ***
PostgreSQL function for checking whether a given year is a leap year.
The function is intended for positive AD years from 1 through 9999. 
   *** */
CREATE OR REPLACE FUNCTION is_leap_year(
  in_year INT = EXTRACT(YEAR FROM CURRENT_DATE)::INT
)
RETURNS BOOLEAN
LANGUAGE plpgsql
STRICT
AS
$$
BEGIN
  IF in_year NOT BETWEEN 1 AND 9999 THEN
    RAISE EXCEPTION 'Year must be between 1 and 9999';
  END IF;

  RETURN pg_input_is_valid(
    lpad(in_year::TEXT, 4, '0') || '-02-29',
    'date'
  );
END;
$$;