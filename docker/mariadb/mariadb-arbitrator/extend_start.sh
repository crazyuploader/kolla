#!/bin/bash

: ${MARIADB_ARBITRATOR_LOG_DIR:=/var/log/kolla/mariadb}

# Create log directory, with appropriate permissions
if [[ ! -d "${MARIADB_ARBITRATOR_LOG_DIR}" ]]; then
    mkdir -p ${MARIADB_ARBITRATOR_LOG_DIR}
fi
if [[ $(stat -c %a ${MARIADB_ARBITRATOR_LOG_DIR}) != "755" ]]; then
    chmod 755 ${MARIADB_ARBITRATOR_LOG_DIR}
fi

# Copy specific garbd config for this arbitrator
if [ ! -z "${MARIADB_SHARD_ID}" ]; then
    rm -f /etc/garbd.cfg
    cp /etc/garbd/shards/garbd-shard-${MARIADB_SHARD_ID}.cfg /etc/garbd.cfg
fi
