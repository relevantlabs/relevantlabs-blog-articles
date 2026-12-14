
#!/usr/bin/env bash
set -o errexit
set -o nounset
set -o pipefail

# Define the first year for which data is available.
declare -r start_year="1880"
# Define the last year for which data is available.
declare -r end_year="2025"
# Run up to N times the number of available CPU cores in parallel.
declare -r max_procs="200%"
# Specify the path to the PostgreSQL connection service file.
declare -r PGSERVICEFILE="./pg_service.conf"
# Specify the connection service name defined in pg_service.conf.
declare -r PGSERVICE="opendata"

#
# Load the dataset for a given year into the database.
#
load() {
  local download_year="${1}"
  local extract_header_file="$(get_output_filename "${download_year}" "header" "extract")"
  local extract_url_file="$(get_output_filename "${download_year}" "url" "extract")"
  local final_csv_file="$(get_output_filename "${download_year}" "csv" "${FUNCNAME[0]}")"
  local final_sql_file="$(get_output_filename "${download_year}" "sql" "${FUNCNAME[0]}")"

  # Check that the CSV file exists before proceeding.
  if [[ ! -f "${final_csv_file}" ]]; then
    echo "ERROR file ${final_csv_file} does not exist."  >&2
    return 1
  fi

  # Initialize the SQL query with a common table expression.
  cat > "${final_sql_file}" <<'SQL'
WITH
SQL

  # Generate the VALUES clause from the CSV data.
  gawk \
    --file "./convert-csv-to-sql.awk" \
    "${final_csv_file}" >> "${final_sql_file}"

  # Append the SQL statements that insert the job metadata and dataset records.
  cat >> "${final_sql_file}" <<'SQL'
, jobs AS (
  INSERT INTO staging.popular_baby_names_jobs (
    job_id,
    job_url,
    job_header
  )
  VALUES (
    DEFAULT,
    :'job_url',
    :'job_header'
  )
  RETURNING job_id
)
INSERT INTO staging.popular_baby_names (
  job_id,
  birth_year,
  sex,
  baby_name,
  total_count
)
SELECT
  jobs.job_id,
  csv_data.birth_year,
  csv_data.sex,
  csv_data.baby_name,
  csv_data.total_count
FROM
  csv_data,
  jobs;
SQL

  # Connect to PostgreSQL and execute the generated SQL in a single transaction.
  psql \
    --single-transaction \
    --set "ON_ERROR_STOP=1" \
    --set "job_header=$(<"${extract_header_file}")" \
    --set "job_url=$(<"${extract_url_file}")" \
    --file "${final_sql_file}"
}

#
# Generate a relative path and file name for a dataset file.
#
get_output_filename () {
  local request_year="${1}"
  local file_format="${2}"
  local type="${3}"
  local dir
  local output_filename

  # Validate the requested processing stage.
  case "${type}" in
    extract|transform|load)
      dir="./data/${type}"
      ;;
    *)
      echo "Invalid type: ${type}" >&2
      return 1
      ;;
  esac

  # Create the output directory if it does not already exist.
  if [[ ! -d "${dir}" ]]
  then
    mkdir --parents "${dir}"
  fi

  output_filename="${dir}/popular_names.${request_year}.${file_format}"

  echo "${output_filename}"
}

export -f get_output_filename
export -f load
export PGSERVICEFILE
export PGSERVICE

# Create the staging tables before loading the data.
psql \
    --single-transaction \
    --set "ON_ERROR_STOP=1" \
    --file "./create-staging-tables.sql"

# Load the data for all years in parallel.
parallel --max-procs="${max_procs}" --line-buffer load ::: $(seq "${start_year}" "${end_year}")

# Update table statistics after loading the data.
psql \
    --set "ON_ERROR_STOP=1" \
    --file "./vacuum-tables.sql"
