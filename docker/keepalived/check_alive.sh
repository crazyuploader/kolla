#!/bin/bash

# This will return 0 when:
# - it successfully pass all checks for all daemons
# Failures return 1

ALL_CHECKS=$(ls /checks | grep 'check_alive_')
RESULT=0

for i in ${ALL_CHECKS}; do
    SERVICE_CHECK_RESULT=$(/checks/${i} && echo 0 || echo 1)
    if [[ "${RESULT}" -eq 0 && "${SERVICE_CHECK_RESULT}" -eq 0 ]]; then
        RESULT=0
    else
        RESULT=1
    fi
done

exit ${RESULT}
