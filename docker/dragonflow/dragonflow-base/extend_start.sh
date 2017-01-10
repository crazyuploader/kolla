#!/bin/bash

if [[ ! -d "/var/log/kolla/dragonflow" ]]; then
    mkdir -p /var/log/kolla/dragonflow
fi
if [[ $(stat -c %a /var/log/kolla/dragonflow) != "755" ]]; then
    chmod 755 /var/log/kolla/dragonflow
fi

. /usr/local/bin/kolla_dragonflow_extend_start
