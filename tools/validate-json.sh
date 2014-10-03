#!/bin/bash
set -e

TMPFILE=$(mktemp)
ret=0

function clean {
    rm -f ${TMPFILE}
}
trap clean EXIT

for f in $(find docker/ -type f -name '*.json');do
    jq . ${f} > /dev/null 2> $TMPFILE || { echo $f; cat $TMPFILE; ret=1; }
done

cat ${TMPFILE}

exit ${ret}
