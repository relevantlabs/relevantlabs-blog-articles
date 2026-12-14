BEGIN {
  FS=","
}
NR == 1 {
  printf "csv_data (%s, %s, %s, %s) AS ( VALUES ", $1, $2, $3, $4
}
NR > 2 {
  printf ",\n"
}
NR > 1 {
  printf "(\047%s\047,\047%s\047,\047%s\047,\047%s\047)", $1, $2, $3, $4
}
END {
  printf ")"
}