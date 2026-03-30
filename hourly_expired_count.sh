#!/bin/bash

if [[ $# -lt 2 ]]; then
    echo "Usage: $0 <req.txt> <success.txt>"
    exit 1
fi

success_file="${@: -3}"
failure_file="${@: -2}"
expired_file="${@: -1}"

# Remaining = input req.txt files
input_files=("${@:1:$#-1}")

echo "===== Hourly count of sender id with delivered ==="
echo

awk -F',' -v success="$success_file" '

### processing success.txt file (delivered)

BEGIN {
    while ((getline line < success) > 0) {
        split(line, f, ",")

        split(f[1], dt, " ")
        gsub("/", "-", dt[1])
        date = dt[1]

        split(dt[2], tm, ":")
        hour = tm[1]

        key = date "," hour "," f[5]
        delivered[key]++
    }
    close(success)
}

### processing main req.txt files for total count

{
    split($1, dt, " ")
    gsub("/", "-", dt[1])
    date = dt[1]

    split(dt[2], tm, ":")
    hour = tm[1]

    key = date "," hour "," $5
    count[key]++
}

### Final output

END {
    for (k in count) {
        d = (k in delivered) ? delivered[k] : 0
        print k "," count[k] "," d
    }
}
' "${input_files[@]}" | sort -t',' -k1,1 -k2,2
