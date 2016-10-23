#!/bin/bash

if [[ ! -d /var/log/kolla/kibana ]]; then
    mkdir -p /var/log/kolla/kibana
fi
if [[ $(stat -c %U:%G /var/log/kolla/kibana) != "kibana:kolla" ]]; then
    chown kibana:kolla /var/log/kolla/kibana
fi
if [[ $(stat -c %a /var/log/kolla/kibana) != "755" ]]; then
    chmod 755 /var/log/kolla/kibana
fi

