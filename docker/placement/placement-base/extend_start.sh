#!/bin/bash

if [[ ! -d "/var/log/kolla/placement" ]]; then
    mkdir -p /var/log/kolla/placement
fi
if [[ $(stat -c %a /var/log/kolla/placement) != "755" ]]; then
    chmod 755 /var/log/kolla/placement
fi

. /usr/local/bin/kolla_placement_extend_start
