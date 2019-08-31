#!/bin/bash

# Copy custom CA certificates to system trusted CA certificates folder
# and run CA update utility

if [[ -d /var/lib/kolla/config_files/ca-certificates ]] && \
[[ ! -z "$(ls -A /var/lib/kolla/config_files/ca-certificates/)" ]]; then
    if [[ -f /etc/debian_version ]]; then
        # Debian, Ubuntu
        cp -r /var/lib/kolla/config_files/ca-certificates \
        /usr/local/share/ca-certificates/kolla-injected-cacerts
        update-ca-certificates
    elif [[ -e /etc/redhat-release ]]; then
        # CentOS, RHEL
        cp /var/lib/kolla/config_files/ca-certificates/* \
        /etc/pki/ca-trust/source/anchors/
        update-ca-trust enable
        update-ca-trust extract
    fi
fi
