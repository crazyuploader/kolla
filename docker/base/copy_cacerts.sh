#!/bin/bash

if [[ -d /var/lib/kolla/config_files/ca-certificates ]] && [[ ! -z "$(ls -A /var/lib/kolla/config_files/ca-certificates/)" ]]; then
    if [[ -f /etc/debian_version ]]; then
        # Debian, Ubuntu
        cp -r /var/lib/kolla/config_files/ca-certificates /usr/local/share/ca-certificates/kolla-injected-cacerts
    elif [[ -e /etc/redhat-release ]]
        # CentOS, RHEL
        cp /var/lib/kolla/config_files/ca-certificates/* /etc/pki/ca-trust/source/anchors/
        update-ca-trust
    fi
fi
