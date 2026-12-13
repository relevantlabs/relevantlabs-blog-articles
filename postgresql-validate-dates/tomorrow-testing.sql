SELECT 'tomorrow'::TEXT, pg_input_is_valid('tomorrow'::TEXT, 'date');
/*
   text   | pg_input_is_valid 
----------+-------------------
 tomorrow | t
(1 row)
*/

SELECT 'tomorrow'::DATE, 'tomorrow'::DATE::TEXT, pg_input_is_valid('tomorrow'::DATE::TEXT, 'date');
/*
    date    |    text    | pg_input_is_valid 
------------+------------+-------------------
 2026-12-12 | 2026-12-12 | t
(1 row)
*/
