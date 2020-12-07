#!/bin/bash

# This will return 0 when it successfully pass all checks for all daemons
# Failures return 1

if [ -d "/checks" ]; then
    CHECKS=$(find /checks -type f)
fi

if [ "${CHECKS}" ]; then
    for check in ${CHECKS}; do
        ${check} || exit 1
    done
else
    # Original single check of haproxy liveness
    echo "show info" | socat unix-connect:/var/lib/kolla/haproxy/haproxy.sock stdio > /dev/null
fi
