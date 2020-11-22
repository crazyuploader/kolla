#!/bin/bash

: ${MAXSCALE_LOG_DIR:=/var/log/kolla/maxscale}

if [[ ! -d "${MAXSCALE_LOG_DIR}" ]]; then
    mkdir -p ${MAXSCALE_LOG_DIR}
fi

if [[ $(stat -c %a ${MAXSCALE_LOG_DIR}) != "755" ]]; then
    chmod 755 ${MAXSCALE_LOG_DIR}
fi
