#!/bin/bash
set -o errexit

# Processing /var/lib/kolla/config_files/config.json
python /usr/local/bin/kolla_set_configs
CMD=$(cat /run_command)
ARGS=""
source kolla_extend_start

echo "Running command: '${CMD}${ARGS}'"
exec ${CMD} ${ARGS}
