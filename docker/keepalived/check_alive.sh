#!/bin/bash

# This will return 0 when it successfully pass all checks for all daemons
# Failures return 1

ALL_CHECKS="/checks/*"

for check in ${ALL_CHECKS}; do
    ${check} || exit 1
done
