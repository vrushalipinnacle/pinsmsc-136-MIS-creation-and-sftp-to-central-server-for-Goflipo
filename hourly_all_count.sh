#!/bin/bash

if [[ $# -lt 4 ]]; then
    echo "Usage: $0 <req.txt> <success.txt> <failure.txt> <expired.txt>"
    exit 1
fi

req_file="$1"
success_file="$2"
failure_file="$3"
expired_file="$4"

awk -F',' -v success="$success_file" -v failure="$failure_file" -v expired="$expired_file" '


### SUCCESS (sender in col 5)
BEGIN {
    while ((getline line < success) > 0) {
        split(line, f, ",")
        if (length(f) < 5) continue

        split(f[1], dt, " ")
        split(dt[2], tm, ":")

        key = dt[1] "," tm[1] "," f[5]
        delivered[key]++
    }
    close(success)

### FAILURE (sender in col 4)
    while ((getline line < failure) > 0) {
        split(line, f, ",")
        if (length(f) < 4) continue

        split(f[1], dt, " ")
        split(dt[2], tm, ":")

        key = dt[1] "," tm[1] "," f[4]
        failed[key]++
    }
    close(failure)

### EXPIRED (sender in col 4)
    while ((getline line < expired) > 0) {
        split(line, f, ",")
        if (length(f) < 4) continue

        split(f[1], dt, " ")
        split(dt[2], tm, ":")

        key = dt[1] "," tm[1] "," f[4]
        expired_cnt[key]++
    }
    close(expired)
}

### REQ (sender in col 5)
{
    split($1, dt, " ")
    split(dt[2], tm, ":")

    key = dt[1] "," tm[1] "," $5
    count[key]++
}




END {
    for (k in count) {
        d = (k in delivered) ? delivered[k] : 0
        fail = (k in failed) ? failed[k] : 0
        e = (k in expired_cnt) ? expired_cnt[k] : 0

        print k "," count[k] "," d "," fail "," e
    }
}

' "$req_file" | sort -t',' -k1,1 -k2,2
