#!/bin/bash
set -o errexit

# Processing /opt/kolla/config_files/config.json as root for security purposes
sudo -E python /usr/local/bin/kolla_set_configs
CMD=$(cat /run_command)
ARGS=""

# Run additional commands if present
source kolla_extend_start

echo "Running command: '${CMD}${ARGS:+ $ARGS}'"
exec ${CMD} ${ARGS}
