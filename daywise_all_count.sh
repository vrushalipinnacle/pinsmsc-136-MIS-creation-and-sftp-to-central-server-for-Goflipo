#!/bin/bash

if [[ $# -lt 4 ]]; then
    echo "Usage: $0 <req_files...> <success.txt> <failure.txt> <expired.txt>"
    exit 1
fi

# last 3 files
success_file="${@: -3:1}"
failure_file="${@: -2:1}"
expired_file="${@: -1}"

# remaining = req files
input_files=("${@:1:$#-3}")

awk -F',' -v success="$success_file" -v failure="$failure_file" -v expired="$expired_file" '

BEGIN {
    print "date,sender_id,total,success,failure,expired"

    # success (col 5)
    while ((getline line < success) > 0) {
        split(line, a, ",")
        if (length(a) < 5) continue

        split(a[1], d, " ")
        key = d[1] "," a[5]
        s[key]++
    }
    close(success)

    # failure (col 4)
    while ((getline line < failure) > 0) {
        split(line, a, ",")
        if (length(a) < 4) continue

        split(a[1], d, " ")
        key = d[1] "," a[4]
        f[key]++
    }
    close(failure)

    # expired (col 4)
    while ((getline line < expired) > 0) {
        split(line, a, ",")
        if (length(a) < 4) continue

        split(a[1], d, " ")
        key = d[1] "," a[4]
        e[key]++
    }
    close(expired)
}

# req (col 5)
{
    split($1, d, " ")
    key = d[1] "," $5
    c[key]++
}

END {
    for (k in c) {
        print k "," c[k] "," (k in s?s[k]:0) "," (k in f?f[k]:0) "," (k in e?e[k]:0)
    }
}
' "${input_files[@]}" | (head -n 1 && tail -n +2 | sort -t',' -k1,1 -k2,2)
