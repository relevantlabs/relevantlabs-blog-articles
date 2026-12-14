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

#
# Transforms a downloaded dataset into a validated CSV file.
#
transform() {
  local download_year="${1}"
  # File paths
  local download_html_file="$(get_output_filename "${download_year}" "html" "extract")"
  local final_csv_file="$(get_output_filename "${download_year}" "csv" "load")"

  # Converting HTML table to XML format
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

  # Convert dataset from XML format to CSV
  convert_xml_to_csv() {
    xsltproc \
      --param "birth_year" "${download_year}" \
      "./convert-xml-to-csv.xslt" \
      -
  }

  # Validate CSV values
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

export -f transform
export -f get_output_filename

parallel --max-procs="${max_procs}" --line-buffer transform ::: $(seq "${start_year}" "${end_year}")