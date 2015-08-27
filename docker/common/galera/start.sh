#!/bin/bash

set -o errexit

CMD="/usr/bin/mysqld_safe"
SERVICE="mariadb"

# Not setting --cmd param will leave CMD unchanged
config=`python /opt/kolla/set_configs.py --service ${SERVICE}`

# loading functions
source /opt/kolla/config/config-galera.sh

# This catches all cases of the BOOTSTRAP variable being set, including empty
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]] && [[ ! -e /var/lib/mysql/cluster.exists ]]; then
    touch /var/lib/mysql/cluster.exists
    populate_db
    bootstrap_db
    /usr/bin/mysqld_safe --wsrep-new-cluster
    exit 0
fi

# Logging from set_configs.py
echo $config

echo "Running command: ${CMD}"
exec $CMD `/command_options`
