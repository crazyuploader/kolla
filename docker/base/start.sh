#!/bin/bash
set -o errexit

# Processing /var/lib/kolla/config_files/config.json
python /usr/local/bin/kolla_set_configs
source kolla_extend_start

CMD=$(cat /run_command)
echo "Running command: '${CMD}'"
exec ${CMD}
