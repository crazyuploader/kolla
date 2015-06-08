#!/bin/bash

. /opt/kolla/kolla-common.sh
. /opt/kolla/config-galera.sh

check_required_vars DB_BIND_ADDRESS DB_CLUSTER_NAME DB_CLUSTER_MASTER \
                    DB_CLUSTER_NODES DB_ROOT_PASSWORD DB_WSREP_METHOD
dump_vars

prepare_db

if [[ "${DB_CLUSTER_MASTER}" == "`hostname`" ]]; then
    IS_MASTER_NODE="--wsrep-new-cluster"
fi

mysqld_safe --init-file=$TEMP_FILE $IS_MASTER_NODE