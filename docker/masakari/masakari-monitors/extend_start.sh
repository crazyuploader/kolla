#!/bin/bash

# Create log dir for masakari logs
MASAKARI_LOG_DIR="/var/log/kolla/masakari"
if [[ ! -d "${MASAKARI_LOG_DIR}" ]]; then
    mkdir -p ${MASAKARI_LOG_DIR}
fi
if [[ $(stat -c %U:%G ${MASAKARI_LOG_DIR}) != "masakari:kolla" ]]; then
    chown masakari:kolla ${MASAKARI_LOG_DIR}
fi
if [[ $(stat -c %a ${MASAKARI_LOG_DIR}) != "755" ]]; then
    chmod 755 ${MASAKARI_LOG_DIR}
fi

. /usr/local/bin/kolla_masakari_extend_start
