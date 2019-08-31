#!/bin/bash

if [[ -d /var/lib/kolla/config_files/ca-certificates ]] && [[ ! -z "$(ls -A /var/lib/kolla/config_files/ca-certificates/)" ]]; then
    cp -r /var/lib/kolla/config_files/ca-certificates /usr/local/share/ca-certificates/kolla-injected-cacerts
    /usr/sbin/update-ca-certificates || /bin/true
fi
