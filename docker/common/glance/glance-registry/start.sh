#!/bin/bash
set -o errexit

CMD="/usr/bin/glance-registry"
ARGS=""

# Loading common functions.
source /opt/kolla/kolla-common.sh

# Config-internal script exec out of this function, it does not return here.
set_configs

# This container needs bootstrapping, where the database init or other one-time
# actions will be performed. DEPLOYMENT_MODEL will set KOLLA_BOOTSTRAP if it
# wants to do a bootstrap, exitting afterwords. After that the container will
# be destroyed and restarted without KOLLA_BOOTSTRAP being set, so the actual
# service will start.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    su -c "glance-manage db_sync" glance
    exit 0
fi

exec $CMD $ARGS
