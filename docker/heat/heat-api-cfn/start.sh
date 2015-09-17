#!/bin/bash
set -o errexit

CMD="/usr/bin/heat-api-cfn"
ARGS=""

# Loading common functions.
source /opt/kolla/kolla-common.sh

# Generate run command
python /opt/kolla/set_configs.py
CMD=$(cat /run_command)

exec $CMD
