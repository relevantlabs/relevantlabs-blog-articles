# Popular Baby Names – Migrating and Validating the Data with PostgreSQL

SQL queries used in my blog page [Popular Baby Names – Migrating and Validating the Data with PostgreSQL](https://www.relevantlabs.pl/2026/2026-12-30-popular-baby-names-migrating-validating-data.html).

## Usage

Execute the SQL queries either by copy-pasting them into PostgreSQL client interface or using the files name as a input for the [`-f`/`--file` option for `psql`](https://www.postgresql.org/docs/current/app-psql.html#APP-PSQL-OPTION-FILE):

```bash
psql --file=path/to/file.sql
```

## Project tree

`./popular-baby-names-migrating-validating-data`
 * `01-migrate-data.sql` - SQL queries for creating "master" table in the `public` schema with constraints and migrating the data from the staging to master table.
 * `02-simple-validation.sql` - SQL query for performing a simple validation of the migrated data.
 * `03-validation.sql` - SQL query for identifying records that are present in the staging table but missing from the master table, as well as records in the master table that are not found in the staging table.
