#!/bin/bash
set -o errexit

# Processing /opt/kolla/config_files/config.json
python /opt/kolla/set_configs.py
source kolla_extend_start

CMD=$(cat /run_command)
echo "Running command: '${CMD}'"
exec ${CMD}
