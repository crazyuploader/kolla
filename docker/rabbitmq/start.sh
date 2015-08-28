#!/bin/bash

set -o errexit

CMD="/usr/sbin/rabbitmq-server"
export SERVICE=rabbitmq

# loading common functions
source /opt/kolla/kolla-common.sh

python /opt/kolla/set_configs.py
CMD=$(cat /command_options)

# loading functions
source /opt/kolla/config-rabbit.sh

# This catches all cases of the BOOTSTRAP variable being set, including empty
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    set_rabbitmq_cookie
    exit 0
fi

echo "Running command: ${CMD} ${ARGS}"
exec $CMD
