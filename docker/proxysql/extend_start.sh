#!/bin/bash

PROXYSQL_LIB_DIR="/var/lib/proxysql"
PROXYSQL_LOG_DIR="/var/log/kolla/proxysql"

if [[ ! -d "${PROXYSQL_LOG_DIR}" ]]; then
    mkdir -p "${PROXYSQL_LOG_DIR}"
fi
chown -R proxysql:kolla "${PROXYSQL_LOG_DIR}"

# Remove DB file as source of true
# for us is config file
rm -f ${PROXYSQL_LIB_DIR}/proxysql.db

# Remove old pid
rm -f ${PROXYSQL_LIB_DIR}/proxysql.pid

# Recreate config file
# from kolla-ansible generated
# configuration files.
#
# ProxySQL internal DB will
# be recreated from config file on start.
kolla_proxysql_config_sync
