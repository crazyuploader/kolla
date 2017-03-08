#!/bin/bash

SNAP_LOG_DIR=/var/log/kolla/snap

if [[ ! -d "${SNAP_LOG_DIR}" ]]; then
    mkdir -p ${SNAP_LOG_DIR}
fi
if [[ $(stat -c %a ${SNAP_LOG_DIR}) != "755" ]]; then
    chmod 755 ${SNAP_LOG_DIR}
fi
