#!/bin/bash

if [[ ! -d "/run/ovn" ]]; then
    sudo mkdir -p /run/ovn
fi
if [[ $(stat -c %U:%G /run/ovn) != "ovn:kolla" ]]; then
    sudo chown -R ovn:kolla /run/ovn
fi
if [[ $(stat -c %a /run/ovn) != "755" ]]; then
    chmod 755 /var/log/kolla/openvswitch
fi
if [[ ! -d "/var/log/kolla/openvswitch" ]]; then
    mkdir -p /var/log/kolla/openvswitch
fi
if [[ $(stat -c %a /var/log/kolla/openvswitch) != "755" ]]; then
    chmod 755 /var/log/kolla/openvswitch
fi
