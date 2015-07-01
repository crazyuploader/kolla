#!/bin/bash
# Load configuration bits from local storage or a bindmounted path. If Ansible
# is in charge, KOLLA_BOOTSTRAP will be set and this will exit cleanly.

set -o errexit

CMD="/usr/bin/glance-api"
ARGS=""

source /opt/kolla/kolla-common.sh

set_configs

if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    exit
fi

exec $CMD $ARGS 
