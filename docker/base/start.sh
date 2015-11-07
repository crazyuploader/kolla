#!/bin/bash
set -o errexit

: ${KOLLA_USER:=root}

# Processing /opt/kolla/config_files/config.json
python /usr/local/bin/kolla_set_configs
CMD=$(cat /run_command)
ARGS=""

# Run additional commands if present
source kolla_extend_start

echo "Running command: '${CMD}${ARGS:+ $ARGS}'"
exec sudo -H -u ${KOLLA_USER} ${CMD} ${ARGS}
