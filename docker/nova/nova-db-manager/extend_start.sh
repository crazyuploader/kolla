#!/bin/bash

if [[ ! -d "/var/log/kolla/nova" ]]; then
    mkdir -p /var/log/kolla/nova
fi
if [[ $(stat -c %a /var/log/kolla/nova) != "755" ]]; then
    chmod 755 /var/log/kolla/nova
fi
if [[ ! -d "/etc/kolla-cron" ]]; then
    mkdir -p /etc/kolla-cron
fi
if [[ $(stat -c %a /etc/kolla-cron) != "755" ]]; then
    chmod 755 /etc/kolla-cron
fi
