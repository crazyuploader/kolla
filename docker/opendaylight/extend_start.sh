#!/bin/bash

OPENDAYLIGHT_LOG_DIR=/var/log/kolla/opendaylight

if [[ ! -d "${OPENDAYLIGHT_LOG_DIR}" ]]; then
    mkdir -p "${OPENDAYLIGHT_LOG_DIR}"
fi
if [[ $(stat -c %a "${OPENDAYLIGHT_LOG_DIR}") != "755" ]]; then
    chmod 755 "${OPENDAYLIGHT_LOG_DIR}"
fi

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    #ODL do something here
    exit 0
fi
