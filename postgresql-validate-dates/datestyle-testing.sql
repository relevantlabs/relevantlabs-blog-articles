SET DateStyle = 'ISO, YMD';                                                                                                                                                                                     
SELECT
    current_setting('DateStyle')
  , DATE '2026-10-31' AS current_format_output
  , pg_input_is_valid('2026-10-31'::TEXT, 'date') AS iso_date  -- ISO 8601 Format
  , pg_input_is_valid('10/31/2026'::TEXT, 'date') AS mdy_date  -- MDY format
  , pg_input_is_valid('31.10.2026'::TEXT, 'date') AS dmy_date; -- DMY format

/*
 current_setting | current_format_output | iso_date | mdy_date | dmy_date 
-----------------+-----------------------+----------+----------+----------
 ISO, YMD        | 2026-10-31            | t        | f        | f
(1 row)
*/

SET DateStyle = 'SQL, US';                                                                                                                                                                                      
SELECT
    current_setting('DateStyle')
  , DATE '2026-10-31' AS current_format_output
  , pg_input_is_valid('2026-10-31'::TEXT, 'date') AS iso_date  -- ISO 8601 Format
  , pg_input_is_valid('10/31/2026'::TEXT, 'date') AS mdy_date  -- MDY format
  , pg_input_is_valid('31.10.2026'::TEXT, 'date') AS dmy_date; -- DMY format

/*
 current_setting | current_format_output | iso_date | mdy_date | dmy_date 
-----------------+-----------------------+----------+----------+----------
 SQL, MDY        | 10/31/2026            | t        | t        | f
(1 row)
*/

SET DateStyle = 'German, DMY';                                                                                                                                                                                  
SELECT
    current_setting('DateStyle')
  , DATE '2026-10-31' AS current_format_output
  , pg_input_is_valid('2026-10-31'::TEXT, 'date') AS iso_date  -- ISO 8601 Format
  , pg_input_is_valid('10/31/2026'::TEXT, 'date') AS mdy_date  -- MDY format
  , pg_input_is_valid('31.10.2026'::TEXT, 'date') AS dmy_date; -- DMY format

/*
 current_setting | current_format_output | iso_date | mdy_date | dmy_date 
-----------------+-----------------------+----------+----------+----------
 German, DMY     | 31.10.2026            | t        | f        | t
(1 row)
*/