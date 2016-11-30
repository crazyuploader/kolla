#!/bin/bash

if [[ ! -d "/var/log/kolla/monsasca" ]]; then
    mkdir -p /var/log/kolla/monsasca
fi
if [[ $(stat -c %a /var/log/kolla/monsasca) != "755" ]]; then
    chmod 755 /var/log/kolla/monsasca
fi

. /usr/local/bin/kolla_monsasca_extend_start
