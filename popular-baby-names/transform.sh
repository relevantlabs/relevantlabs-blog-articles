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

#
# Transform a downloaded dataset into a validated CSV file.
#
transform() {
  local download_year="${1}"

  # Define the input and output file paths.
  local download_html_file="$(get_output_filename "${download_year}" "html" "extract")"
  local final_csv_file="$(get_output_filename "${download_year}" "csv" "load")"

  # Extract the relevant HTML table and wrap it in an XML document.
  convert_html_to_xml() {
    echo '<?xml version="1.0" encoding="UTF-8"?>'
    echo '<entries>'
    xmllint --html \
            --nowarning \
            --recover \
            --xpath "//*[@summary='Popularity for top 1000']/*[@align='right']" \
            <(sed 's#</table></p>#</table>#g' "${download_html_file}")
    echo '</entries>'
  }

  # Transform the XML document into CSV format using XSLT.
  convert_xml_to_csv() {
    xsltproc \
      --param "birth_year" "${download_year}" \
      "./convert-xml-to-csv.xslt" \
      -
  }

  # Validate the CSV data and write the results to the output file.
  validate_csv() {
    gawk \
      --file "./validate-csv.awk" \
      --assign download_year="${download_year}" \
      > "${final_csv_file}"
  }

  echo "${download_year} Processing..."
  convert_html_to_xml | \
    convert_xml_to_csv | \
    validate_csv

  echo "${download_year} Done..."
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

export -f transform
export -f get_output_filename

# Process all years in parallel, using the configured concurrency limit.
parallel --max-procs="${max_procs}" --line-buffer transform ::: $(seq "${start_year}" "${end_year}")
