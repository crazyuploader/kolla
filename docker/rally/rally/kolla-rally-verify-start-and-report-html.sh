#!/bin/bash

args="$@"

rm -rf /tmp/run
rm -rf /tmp/report.html

rally $args > /tmp/run 2>&1
RESULT=${?}
VERIFY_UUID=$(grep 'UUID=' /tmp/run | sed -e 's/\(.*UUID=\)\(.*\)\().*\)/\2/g' | tail -n 1)

rally verify report --uuid ${VERIFY_UUID} --type html --to /tmp/report.html > /dev/null 2>&1

cat /tmp/report.html

exit ${RESULT}
