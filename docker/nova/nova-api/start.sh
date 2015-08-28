#!/bin/bash
set -o errexit

CMD="/usr/bin/nova-api"
export SERVICE=nova-api

# Loading common functions.
source /opt/kolla/kolla-common.sh

# Execute config strategy
set_configs

python /opt/kolla/set_configs.py
ARGS=$(cat /command_options)

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    su -s /bin/sh -c "nova-manage db sync" nova
    exit 0
fi

echo "Running command: ${CMD} ${ARGS}"
exec $CMD $ARGS
