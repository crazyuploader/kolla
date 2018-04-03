#!/bin/bash

# NOTE(pbourke): httpd will not clean up after itself in some cases which
# results in the container not being able to restart. (bug #1489676, 1557036)
if [[ "${KOLLA_BASE_DISTRO}" =~ debian|ubuntu ]]; then
    # Loading Apache2 ENV variables
    . /etc/apache2/envvars
    rm -rf /var/run/apache2/*
else
    rm -rf /var/run/httpd/* /run/httpd/* /tmp/httpd*
fi

# Create log directory, with appropriate permissions
MONASCA_API_LOG_DIR="/var/log/kolla/monasca/monasca-api"
if [[ ! -d "$MONASCA_API_LOG_DIR" ]]; then
    mkdir -p $MONASCA_API_LOG_DIR
fi
if [[ $(stat -c %U:%G ${MONASCA_API_LOG_DIR}) != "monasca:kolla" ]]; then
    chown monasca:kolla ${MONASCA_API_LOG_DIR}
fi
if [[ $(stat -c %a ${MONASCA_API_LOG_DIR}) != "755" ]]; then
    chmod 755 ${MONASCA_API_LOG_DIR}
fi
