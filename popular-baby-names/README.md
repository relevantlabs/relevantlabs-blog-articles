# Popular baby names from U.S. Social Security Administration

Bash scripts and helper files used in my blog page [Popular baby names from U.S. Social Security Administration](https://relevantlabs.pl/2026/2026-08-05-popular-baby-names.html).

## Usage

The scripts included in the folder allow to build a simple data pipeline to extract the dataset of popular baby names from the [U.S. Social Security Administration (SSA)](https://www.ssa.gov/OACT/babynames/index.html) website, transform and validate it using common Bash utilities, and finally load it into PostgreSQL. The resulting dataset can then be used for further analysis and statistical computations.

The process is divided into three parts:

1. Extracting the data from the website.
2. Transforming the downloaded dataset from HTML to CSV format.
3. Loading the tranformed data into a PostgreSQL database.

### Extracting the data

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

For more detailed explanation of the scripts, please see my [blog page](https://relevantlabs.pl/2026/2026-08-05-popular-baby-names.html).


## Project tree

`./popular-baby-names`
 * `convert-csv-to-sql.awk` - AWK script used for converting CSV formatted data to corresponding SQL query.
 * `convert-xml-to-csv.xlst` - XLST configuration file used for converting a XML formatted data to CSV.
 * `create-staging-tables.sql` - SQL queries used for creating staging tables in a PostgreSQL database.
 * `extract.sh` - Bash script used for extracting the data from the .S. Social Security Administration website.
 * `load.sh` - Bash script for loading the transformed data into a PostgreSQL database.
 * `pg_service.conf` - Configuration file for connecting to a PostgreSQL database.
 * `transform.sh` - Bash script for transforming downloaded dataset from HTML to CSV format.
 * `vacuum-tables.sql` - SQL script for vacumming newly created tables.
 * `validate-csv.awk` - AWK script for validating data types in a corresponding CSV file.


Additionally, the scripts create the following directory tree, where the process data is saved:

```
.
└── data
    ├── extract
    └── load
```
