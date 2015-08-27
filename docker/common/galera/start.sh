#!/bin/bash

set -o errexit

CMD="/usr/bin/mysqld_safe"
# TODO(rhallisey): If ansible copies config.json to /opt/kolla this
# won't be needed anymore. Currently it copies to /opt/kolla/<service>/config.json
SERVICE="mariadb"

config_output=`python /opt/kolla/set_configs.py --service ${SERVICE}`
ARGS=`cat /command_options`

# loading functions
source /opt/kolla/config/config-galera.sh

# This catches all cases of the BOOTSTRAP variable being set, including empty
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]] && [[ ! -e /var/lib/mysql/cluster.exists ]]; then
    ARGS="--wsrep-new-cluster"
    touch /var/lib/mysql/cluster.exists
    populate_db
    bootstrap_db
else
    # Logging from set_configs.py
    echo $config_outputA
fi

echo "Running command: ${CMD} ${ARGS}"
exec $CMD $ARGS
