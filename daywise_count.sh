#!/bin/bash

if [[ $# -lt 1 ]]; then
    echo "Usage: $0 <file1> [file2 ...]"
    exit 1
fi

echo "==== Daywise Count of senderID ===="
echo

awk -F',' '
{
    split($1, dt, " ")
    gsub("/", "-", dt[1])
    key = dt[1] "," $5
    count[key]++
}
END {
    for (k in count)
        print k "," count[k]
}
' "$@" | sort -t',' -k1,1 -k2,2
