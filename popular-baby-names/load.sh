#!/usr/bin/env bash
set -o errexit
set -o nounset
set -o pipefail

# Declare earliest year that the dataset is available for.
declare -r start_year="1880"
# Declare latest year that the dataset is available for.
declare -r end_year="2025"
# Multiply N% with the number of CPUs.
declare -r max_procs="200%"
# Specify the location of the PostgreSQL connection service file.
declare -r PGSERVICEFILE="./pg_service.conf"
# Specify the service name defined in pg_service.conf.
declare -r PGSERVICE="opendata"

#
# Load the dataset into the database.
#
load() {
  local download_year="${1}"
  local extract_header_file="$(get_output_filename "${download_year}" "header" "extract")"
  local extract_url_file="$(get_output_filename "${download_year}" "url" "extract")"
  local final_csv_file="$(get_output_filename "${download_year}" "csv" "${FUNCNAME[0]}")"
  local final_sql_file="$(get_output_filename "${download_year}" "sql" "${FUNCNAME[0]}")"

  # Throw an error if the final CSV file does not exist.
  if [[ ! -f "${final_csv_file}" ]]; then
    echo "ERROR file ${final_csv_file} does not exist."  >&2
    return 1
  fi

  # Generate the initial part of the query.
  cat > "${final_sql_file}" <<'SQL'
WITH
SQL

  # Dynamically generate the VALUES list.
  gawk \
    --file "./convert-csv-to-sql.awk" \
    "${final_csv_file}" >> "${final_sql_file}"

  # Add the remaining part of the query.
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

  # Connect to the database server and execute the query.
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

  # Check that the type is valid.
  case "${type}" in
    extract|transform|load)
      dir="./data/${type}"
      ;;
    *)
      echo "Invalid type: ${type}" >&2
      return 1
      ;;
  esac

  # Ensure that the output directory exists; create it if it is missing.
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

# Create the staging tables.
psql \
    --single-transaction \
    --set "ON_ERROR_STOP=1" \
    --file "./create-staging-tables.sql"

# Load the data into the database.
parallel --max-procs="${max_procs}" --line-buffer load ::: $(seq "${start_year}" "${end_year}")

# Update database statistics.
psql \
    --set "ON_ERROR_STOP=1" \
    --file "./vacuum-tables.sql"
