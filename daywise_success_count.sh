#!/bin/bash

if [[ $# -lt 2 ]]; then
    echo "Usage: $0 <file1> [file2 ...] <success_file>"
    exit 1
fi

# Last argument = success file
success_file="${@: -1}"

# Remaining = input files
input_files=("${@:1:$#-1}")

echo "==== Daywise Count of senderID with Delivered ===="
echo

awk -F',' -v success="$success_file" '

# -------------------------
# First: process success file
# -------------------------
BEGIN {
    while ((getline line < success) > 0) {
        split(line, f, ",")

        split(f[1], dt, " ")
        gsub("/", "-", dt[1])
        date = dt[1]

        key = date "," f[5]
        delivered[key]++
    }
    close(success)
}

# -------------------------
# Process input files (total count)
# -------------------------
{
    split($1, dt, " ")
    gsub("/", "-", dt[1])
    date = dt[1]

    key = date "," $5
    count[key]++
}

# -------------------------
# Final output
# -------------------------
END {
    for (k in count) {
        d = (k in delivered) ? delivered[k] : 0
        print k "," count[k] "," d
    }
}
' "${input_files[@]}" | sort -t',' -k1,1 -k2,2
