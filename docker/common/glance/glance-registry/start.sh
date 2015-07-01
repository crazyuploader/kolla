#!/bin/bash
# Load configuration bits from local storage or a bindmounted path. If Ansible
# is in charge, KOLLA_BOOTSTRAP will be set and this will exit cleanly after
# syncing the database.

set -o errexit

CMD="/usr/bin/glance-registry"
ARGS=""

source /opt/kolla/kolla-common.sh

set_configs

if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    /usr/bin/glance-manage db_sync
    exit
fi

exec $CMD $ARGS 
