#!/bin/bash

# Define variables for repeating paths
LOG_DIR="/var/log/kolla/${RABBITMQ_LOGGING_DIR}"
LIB_DIR="/var/lib/rabbitmq"

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    sudo chown -R rabbitmq: ${LIB_DIR}

# NOTE(sbezverk): In kubernetes environment, if this file exists from previous
# bootstrap, the system does not allow to overwrite it (it bootstrap files with
# permission denied error) but it allows to delete it and then recreate it.
    if [[ -e "${LIB_DIR}/.erlang.cookie" ]]; then
        rm -f ${LIB_DIR}/.erlang.cookie
    fi
    echo "${RABBITMQ_CLUSTER_COOKIE}" > ${LIB_DIR}/.erlang.cookie
    chmod 400 ${LIB_DIR}/.erlang.cookie
    exit 0
fi

if [[ ! -d "${LOG_DIR}" ]]; then
    mkdir -p ${LOG_DIR}
fi
if [[ $(stat -c %a ${LOG_DIR}) != "755" ]]; then
    chmod 755 ${LOG_DIR}
fi
