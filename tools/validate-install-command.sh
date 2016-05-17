#!/bin/bash

RES=0

for dockerfile in "$@"; do
    if grep "apt-get install\|yum install" "$dockerfile"; then
        echo "ERROR: $dockerfile has incorrect install command" >&2
        RES=1
    fi
done

exit $RES
