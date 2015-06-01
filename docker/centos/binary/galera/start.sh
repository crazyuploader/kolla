#!/bin/bash

. /opt/kolla/kolla-common.sh
. /opt/kolla/config-galera.sh

check_required_vars DB_BIND_ADDRESS DB_CLUSTER_NAME DB_CLUSTER_NODES \
                    DB_CLUSTER_NODES DB_ROOT_PASSWORD DB_WSREP_METHOD
dump_vars

configure_db

if [[ "${CLUSTER_MASTER}" == "`hostname`" ]]; then
    MASTER_NODE="--wsrep-new-cluster"
fi

mysqld_safe --init-file="$TEMP_FILE" $MASTER_NODE