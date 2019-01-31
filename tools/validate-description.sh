#!/bin/bash

RES=0

for dockerfile in "$@"; do
    if ! grep -q '^LABEL description' "$dockerfile"; then
        echo "ERROR: $dockerfile has missing LABEL description" >&2
        RES=1
    fi
done

# Make this informational only until all Dockerfile's have Description
# exit $RES
