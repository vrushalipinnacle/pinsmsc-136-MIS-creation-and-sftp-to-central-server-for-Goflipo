#!/bin/bash

if [[ $# -lt 1 ]]; then
    echo "Usage: $0 <file1> [file2 ...]"
    exit 1
fi

echo "===== Hourly count of sender id ==="
echo

awk -F',' '
{
    # Extract date and hour
    
    split($1, dt, " ")
    gsub("/", "-", dt[1])
    date = dt[1]
    split(dt[2], tm, ":")
    hour = tm[1]

    # Key = date + hour + senderID
    
    key = date "," hour "," $5
    count[key]++
}
END {
    for (k in count) print k "," count[k]
}
' "$@" | sort -t',' -k1,1 -k2,2
