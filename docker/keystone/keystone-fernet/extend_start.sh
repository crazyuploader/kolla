#!/bin/bash

FERNET_SYNC=/usr/bin/fernet-node-sync.sh

if [[ -f "${FERNET_SYNC}" ]]; then
    ${FERNET_SYNC}
fi