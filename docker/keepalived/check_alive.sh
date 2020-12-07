#!/bin/bash

# This will return 0 when it successfully pass all checks for all daemons
# Failures return 1

CHECKS=$(find /tmp/checks -type f)

for check in ${CHECKS}; do
    ${check} || exit 1
done
