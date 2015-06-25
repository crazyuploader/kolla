#!/bin/bash

set -o errexit

CMD="/usr/bin/mysqld_safe"
ARGS=""

# loading common functions
source /opt/kolla/kolla-common.sh

# config-internal script exec out of this function, it does not return here
set_configs

# This catches all cases of the BOOTSTRAP variable being set, including empty
if [[ "${!BOOTSTRAP[@]}" ]] && [[ ! -e /var/lib/mysql/cluster.exists ]]; then
    ARGS="--wsrep-new-cluster"
    touch /var/lib/mysql/cluster.exists
    populate_db
    bootstrap_db
fi

exec $CMD $ARGS
