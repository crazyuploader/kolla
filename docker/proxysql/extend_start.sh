#!/bin/bash

PROXYSQL_LIB_DIR="/var/lib/proxysql"
PROXYSQL_LOG_DIR="/var/log/kolla/proxysql"
PROXYSQL_CONF_DIR="/etc/proxysql"
PROXYSQL_CONF_USERS_DIR="/etc/proxysql/users"
PROXYSQL_CONF_RULES_DIR="/etc/proxysql/rules"

# Delete DB file as for us source of true is 
# config file
rm -f ${PROXYSQL_LIB_DIR}/proxysql.db

if [[ ! -d "${PROXYSQL_CONF_DIR}" ]]; then
    mkdir -p "${PROXYSQL_CONF_DIR}"
fi
if [[ $(stat -c %U:%G "${PROXYSQL_CONF_DIR}") != "proxysql:proxysql" ]]; then
    chown proxysql:proxysql "${PROXYSQL_CONF_DIR}"
fi

if [[ ! -d "${PROXYSQL_CONF_USERS_DIR}" ]]; then
    mkdir -p "${PROXYSQL_CONF_USERS_DIR}"
fi
if [[ $(stat -c %U:%G "${PROXYSQL_CONF_USERS_DIR}") != "proxysql:proxysql" ]]; then
    chown proxysql:proxysql "${PROXYSQL_CONF_USERS_DIR}"
fi

if [[ ! -d "${PROXYSQL_CONF_RULES_DIR}" ]]; then
    mkdir -p "${PROXYSQL_CONF_RULES_DIR}"
fi
if [[ $(stat -c %U:%G "${PROXYSQL_CONF_RULES_DIR}") != "proxysql:proxysql" ]]; then
    chown proxysql:proxysql "${PROXYSQL_CONF_RULES_DIR}"
fi

if [[ ! -d "${PROXYSQL_LOG_DIR}" ]]; then
    mkdir -p "${PROXYSQL_LOG_DIR}"
fi
if [[ $(stat -c %U:%G "${PROXYSQL_LOG_DIR}") != "proxysql:kolla" ]]; then
    chown proxysql:kolla "${PROXYSQL_LOG_DIR}"
fi

if [[ ! -d "${PROXYSQL_LIB_DIR}" ]]; then
    mkdir -p "${PROXYSQL_LIB_DIR}"
fi
if [[ $(stat -c %U:%G "${PROXYSQL_LIB_DIR}") != "proxysql:kolla" ]]; then
    chown proxysql:kolla "${PROXYSQL_LIB_DIR}"
fi

kolla_proxysql_config_sync
