#!/bin/bash

mkdir -p "/run/openvswitch"
if [[ ! -e "/var/lib/openvswitch/conf.db" ]]; then
    ovsdb-tool create "/var/lib/openvswitch/conf.db"
fi
<<<<<<< HEAD   (1b880e neutron-dhcp-agent: change dnsmasq.log rights)
=======

if [[ $(ovsdb-tool needs-conversion /var/lib/openvswitch/conf.db) == yes ]]; then
    ovsdb-tool convert "/var/lib/openvswitch/conf.db"
fi

if [[ ! -r "/var/log/kolla/openvswitch/ovsdb-server.log" ]]; then
    touch /var/log/kolla/openvswitch/ovsdb-server.log
    chown openvswitch:openvswitch /var/log/kolla/openvswitch/ovsdb-server.log
fi
>>>>>>> CHANGE (a9c94a openvswitch: Fix logs dir permission)
