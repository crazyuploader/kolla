#!/bin/bash

echo "Running the kolla-common script"
. /opt/kolla/kolla-common.sh
. /opt/kolla/config-galera.sh


configure_db

if [[ "${CLUSTER_MASTER}" == "`hostname`" ]]; then
    echo "STARTING NEW CLUSTER..."
    mysqld_safe --init-file="$TEMP_FILE" --wsrep-new-cluster
else
    echo "JOINING CLUSTER..."
    mysqld_safe --init-file="$TEMP_FILE"
fi