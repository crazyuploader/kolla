#!/bin/bash

. /opt/kolla/kolla-common.sh
. /opt/kolla/config-galera.sh

check_required_vars DB_CLUSTER_MASTER
prepare_db

if [[ "${DB_CLUSTER_MASTER}" == "`hostname`" ]] && ! [[ -a /var/lib/mysql/cluster.exists ]]; then
    IS_MASTER_NODE="--wsrep-new-cluster"
    touch /var/lib/mysql/cluster.exists
fi

mysqld_safe --init-file=$INIT_SQL $IS_MASTER_NODE