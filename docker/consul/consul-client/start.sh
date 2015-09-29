#!/bin/bash
set -o errexit

# Loading common functions.
source /opt/kolla/kolla-common.sh

# Execute config strategy
set_configs

CMD='/bin/consul'
# ARGS="agent -server -config-dir=/config"
ARGS=" agent -config-file=/etc/consul/consul.json -config-dir /etc/consul/services  "

echo "Running command: ${CMD}"
exec $CMD $ARGS
