#!/bin/bash

if [[ ! -d "/var/log/kolla/openvswitch" ]]; then
    mkdir -p /var/log/kolla/openvswitch
fi
if [[ $(stat -c %a /var/log/kolla/openvswitch) != "2755" ]]; then
    chmod 2755 /var/log/kolla/openvswitch
fi

chown -R openvswitch:kolla /var/log/kolla/openvswitch

. /usr/local/bin/kolla_openvswitch_extend_start
