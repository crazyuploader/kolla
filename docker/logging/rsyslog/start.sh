#!/bin/bash
set -o errexit

# Loading common functions.
source /opt/kolla/kolla-common.sh

if [[ -f "/dev/log" ]] || [[ -d "/dev/log" ]]; then
    rm -rf /dev/log
fi

exec $CMD $ARGS
