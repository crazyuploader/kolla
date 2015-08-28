#!/bin/bash
set -o errexit

CMD="/usr/bin/ironic-api"
ARGS=""

source /opt/kolla/kolla-common.sh
set_configs

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    su -s /bin/sh -c "ironic-dbsync create_schema" ironic
    exit 0
fi

exec $CMD $ARGS
