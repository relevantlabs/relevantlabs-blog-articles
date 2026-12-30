# Popular Baby Names – Exploring the Data with PostgreSQL

SQL queries used in my blog page [Popular Baby Names – Exploring the Data with PostgreSQL](https://www.relevantlabs.pl/2027/2027-01-05-popular-baby-names-exploring-data.html).

## Usage

Execute the SQL queries either by copy-pasting them into PostgreSQL client interface or using the files name as a input for the [`-f`/`--file` option for `psql`](https://www.postgresql.org/docs/current/app-psql.html#APP-PSQL-OPTION-FILE):

```bash
psql --file=path/to/file.sql
```

## Project tree

`./popular-baby-names-exploring-data`
 * `01-unique-names.sql` - SQL query for viewing the number of unique names per gender.
 * `02-recreate-rank-column.sql` - SQL query for recreating the Rank column.
 * `03-cumulative-popularity-rankings.sql` - SQL query for calculating cumulative popularity rankings.
 * `04-ranking-total-occurrences.sql` - SQL query for comparing the rankings based on total occurrences.
 * `05-popularity-of-a-name.sql` - SQL query for presenting a histogram representing popularity of a name.
 * `06-popularity-social-generations.sql` - SQL query for presenting most popular names for social generations.
 * `07-possible-influence.sql` - SQL queries for calculating percentage change over the previous calendar year (Possible influence of people and events on naming trends section), and showing the case with the name "Marquita"
