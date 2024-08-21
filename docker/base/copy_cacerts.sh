#!/bin/bash

# Copy custom CA certificates to system trusted CA certificates folder
# and run CA update utility

# Remove old certificates
rm -f /usr/local/share/ca-certificates/kolla-customca-* \
        /etc/pki/ca-trust/source/anchors/kolla-customca-*

if [[ -d /tmp/ca-certificates ]] && \
        [[ ! -z "$(ls -A /tmp/ca-certificates/)" ]]; then
    if [[ -e /etc/debian_version ]]; then
        # Debian, Ubuntu
        for cert in /tmp/ca-certificates/*; do
            file=$(basename "$cert")
            cp $cert "/usr/local/share/ca-certificates/kolla-customca-$file"
        done
        update-ca-certificates
    elif [[ -e /etc/redhat-release ]]; then
        # CentOS
        for cert in /tmp/ca-certificates/*; do
            file=$(basename "$cert")
            cp $cert "/etc/pki/ca-trust/source/anchors/kolla-customca-$file"
        done
        update-ca-trust
    fi
fi
