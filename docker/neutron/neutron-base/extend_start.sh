#!/bin/bash

if [[ ! -d "/var/log/kolla/neutron" ]]; then
    mkdir -p /var/log/kolla/neutron
fi
if [[ $(stat -c %a /var/log/kolla/neutron) != "755" ]]; then
    chmod 755 /var/log/kolla/neutron
fi

if [[ ${KOLLA_LEGACY_IPTABLES} == "yes" && -x /usr/sbin/iptables ]]; then
    sudo /usr/bin/update-alternatives --set iptables /usr/sbin/iptables-legacy
    sudo /usr/bin/update-alternatives --set iptables /usr/sbin/ip6tables-legacy
fi

. /usr/local/bin/kolla_neutron_extend_start
