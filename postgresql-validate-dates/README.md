# Validating dates in PostgreSQL using pg_input_is_valid()

SQL queries used in my blog page [Validating dates in PostgreSQL using pg_input_is_valid()](https://www.relevantlabs.pl/2026/2026-11-03-validate-dates-with-pg_input_is_valid.html).

## Usage

Execute the SQL queries either by copy-pasting them into PostgreSQL client interface or using the files name as a input for the [`-f`/`--file` option for `psql`](https://www.postgresql.org/docs/current/app-psql.html#APP-PSQL-OPTION-FILE):

```bash
psql --file=path/to/file.sql
```

## Project tree

`./postgresql-regression`
 * `datestyle-testing.sql` - SQL queries for testing dates against different DateStyle configuration.
 * `is_leap_year.sql` - SQL function for checking whether a given year is a leap year.
 * `leap-year-queries.sql` - SQL queries used for testing leap years.
 * `tomorrow-testing.sql` - SQL queries for testing string tomorrow for date data type.
