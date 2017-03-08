#!/bin/bash

SNAP_LOG_DIR=/var/log/kolla/snap

if [[ ! -d "${SNAP_LOG_DIR}" ]]; then
    mkdir -p ${SNAP_LOG_DIR}
fi
if [[ $(stat -c %a ${SNAP_LOG_DIR}) != "755" ]]; then
    chmod 755 ${SNAP_LOG_DIR}
fi
# Only update permissions if permissions need to be updated
if [[ $(stat -c %U:%G ${SNAP_LOG_DIR}) != "snap:kolla" ]]; then
    chown snap: ${SNAP_LOG_DIR}
fi
