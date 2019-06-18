#!/bin/bash

# Create log directory, with appropriate permissions
KAPACITOR_LOG_DIR=/var/log/kolla/kapacitor

if [[ ! -d "${KAPACITOR_LOG_DIR}" ]]; then
    mkdir -p ${KAPACITOR_LOG_DIR}
fi
if [[ $(stat -c %a ${KAPACITOR_LOG_DIR}) != "755" ]]; then
    chmod 755 ${KAPACITOR_LOG_DIR}
fi
