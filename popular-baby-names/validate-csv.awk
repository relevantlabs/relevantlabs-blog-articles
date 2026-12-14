BEGIN {
  FS=","
}
# No need to validate the headers
NR == 1 {
  print $0
}
# Validate rows with data
NR > 1 \
&& $1 ~/^[0-9]{4}$/ \
&& $1 == download_year \
&& $2 ~ /^[mf]$/ \
&& $3 ~ /^[A-Za-z]{2,}$/ \
&& $4 ~/^[1-9][0-9]*$/ {
  print $0
}
