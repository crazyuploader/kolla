#!/bin/bash

set -o errexit

CMD="/usr/bin/mysqld_safe"
export SERVICE=mariadb

# Loading common functions
source /opt/kolla/kolla-common.sh

python /opt/kolla/set_configs.py
CMD=$(cat /command_options)

# Loading functions
source /opt/kolla/config/config-galera.sh

chown mysql: /var/lib/mysql

# This catches all cases of the BOOTSTRAP variable being set, including empty
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]] && [[ ! -e /var/lib/mysql/cluster.exists ]]; then
    ARGS="--wsrep-new-cluster"
    touch /var/lib/mysql/cluster.exists
    populate_db
    bootstrap_db
fi

echo "Running command: ${CMD} ${ARGS}"
exec $CMD $ARGS
