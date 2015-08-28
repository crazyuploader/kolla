#!/bin/bash
set -o errexit

CMD="/usr/bin/nova-consoleauth"
export SERVICE=nova-consoleauth

# Loading common functions.
source /opt/kolla/kolla-common.sh

# Execute config strategy
set_configs

python /opt/kolla/set_configs.py
ARGS=$(cat /command_options)

echo "Running command: ${CMD} ${ARGS}"
exec $CMD $ARGS
