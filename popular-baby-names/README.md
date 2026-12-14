# Popular baby names from the U.S. Social Security Administration

Bash scripts and helper files used in my blog post [Popular baby names from the U.S. Social Security Administration](https://relevantlabs.pl/2026/2026-08-05-popular-baby-names.html).

## Usage

The scripts in this repository implement a simple data pipeline for extracting the dataset of popular baby names from the [U.S. Social Security Administration (SSA)](https://www.ssa.gov/OACT/babynames/index.html) website, transforming and validating it using common Bash utilities, and finally loading it into PostgreSQL. The resulting dataset can then be used for further analysis and statistical computations.

The process is divided into three stages:

1. Extracting the data from the website.
2. Transforming the downloaded dataset from HTML to CSV format.
3. Loading the transformed data into a PostgreSQL database.

### Extract the data

```bash
bash ./extract.sh
```

### Transform the data

```bash
bash ./transform.sh
```

### Load the data

```bash
bash ./load.sh
```

For a more detailed explanation of the scripts, please see the [blog post](https://relevantlabs.pl/2026/2026-08-05-popular-baby-names.html).

## Project structure

`./popular-baby-names`

- `convert-csv-to-sql.awk` - AWK script for converting CSV data into SQL statements.
- `convert-xml-to-csv.xslt` - XSLT stylesheet for converting XML data into CSV format.
- `create-staging-tables.sql` - SQL script for creating staging tables in PostgreSQL.
- `extract.sh` - Bash script for extracting data from the U.S. Social Security Administration website.
- `load.sh` - Bash script for loading the transformed data into PostgreSQL.
- `pg_service.conf` - Configuration file containing PostgreSQL connection service settings.
- `transform.sh` - Bash script for transforming the downloaded dataset from HTML to CSV format.
- `vacuum-tables.sql` - SQL script for vacuuming and analyzing the staging tables.
- `validate-csv.awk` - AWK script for validating the data in the CSV file.

In addition, the scripts create the following directory structure to store the downloaded and processed data:

```text
.
└── data
    ├── extract
    └── load
```