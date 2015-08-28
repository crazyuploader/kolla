#!/bin/bash
set -o errexit

CMD="/usr/bin/nova-conductor"
export SERVICE=nova-conductor

# Loading common functions.
source /opt/kolla/kolla-common.sh

# Execute config strategy
set_configs

python /opt/kolla/set_configs.py
ARGS=$(cat /command_options)

echo "Running command: ${CMD} ${ARGS}"
exec $CMD $ARGS
