#!/bin/bash

set -o errexit

CMD="/usr/bin/mysqld_safe"
# TODO(rhallisey): If ansible copies config.json to /opt/kolla this
# won't be needed anymore. Currently it copies to /opt/kolla/<service>/config.json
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
    exit $?
fi

# Logging from set_configs.py
echo $config

echo "Running command: ${CMD}" `cat /command_options`
exec $CMD `/command_options`
