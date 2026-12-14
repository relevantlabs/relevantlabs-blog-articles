#!/usr/bin/env bash
set -o errexit
set -o nounset
set -o pipefail

# Define the first year for which data is available.
declare -r start_year="1880"
# Define the last year for which data is available.
declare -r end_year="2025"
# Limit the number of concurrent jobs.
declare -r max_procs="1"

#
# Download the dataset for a given year.
#
extract() {
  local download_year="${1}"
  local data="year=${download_year}&top=1000&number=n&token=Submit"
  local download_html_file="$(get_output_filename "${download_year}" "html" "${FUNCNAME[0]}")"
  local download_header_file="$(get_output_filename "${download_year}" "header" "${FUNCNAME[0]}")"
  local download_url_file="$(get_output_filename "${download_year}" "url" "${FUNCNAME[0]}")"
  local download_url="https://www.ssa.gov/cgi-bin/popularnames.cgi"
  local referer="https://www.ssa.gov/OACT/babynames/index.html"

  echo "${download_year} Downloading data..."
  curl --fail \
       --show-error \
       --location \
       --header "User-Agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/151.0.0.0 Safari/537.36" \
       --header "Accept: text/html" \
       --header "Accept-Language: en,en-US;q=0.5" \
       --header "Referer: ${referer}" \
       --silent \
       --request POST \
       --data "${data}" \
       --dump-header "${download_header_file}" \
       --output "${download_html_file}" \
       "${download_url}"

  # Save the request URL and submitted form data for reference.
  echo "${download_url}" > "${download_url_file}"
  echo "${data}" >> "${download_url_file}"

  # Convert the downloaded files to Unix line-ending format.
  dos2unix --keepdate --quiet "${download_html_file}"
  dos2unix --keepdate --quiet "${download_header_file}"
  dos2unix --keepdate --quiet "${download_url_file}"

  # Wait briefly before the next request to reduce server load.
  sleep 1
}

#
# Generate the relative path and file name for a dataset file.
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
export -f extract

# Process years sequentially to avoid placing unnecessary load
# on the data provider's servers.
parallel --max-procs="${max_procs}" --line-buffer extract ::: $(seq "${start_year}" "${end_year}")
