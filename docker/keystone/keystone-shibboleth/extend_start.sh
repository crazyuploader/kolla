#!/bin/bash

KEYSTONE_SHIBBOLETH_LOG_DIR="/var/log/kolla/keystone/shibboleth"
if [[ ! -d "${KEYSTONE_SHIBBOLETH_LOG_DIR}" ]]; then
    mkdir -p ${KEYSTONE_SHIBBOLETH_LOG_DIR}
fi
if [[ $(stat -c %U:%G ${KEYSTONE_SHIBBOLETH_LOG_DIR}) != "keystone:kolla" ]]; then
    chown -R keystone:kolla ${KEYSTONE_SHIBBOLETH_LOG_DIR}
fi

KEYSTONE_SHIBBOLETH_RUN_DIR="/var/run/shibboleth"
if [[ $(stat -c %U:%G ${KEYSTONE_SHIBBOLETH_RUN_DIR}) != "keystone:keystone" ]]; then
    chown -R keystone:keystone ${KEYSTONE_SHIBBOLETH_RUN_DIR}
fi
