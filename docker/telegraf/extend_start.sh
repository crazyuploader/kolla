#!/bin/bash

if [[ ! -d "/var/log/kolla/telegraf" ]]; then
    mkdir -p /var/log/kolla/telegraf
fi
if [[ $(stat -c %a /var/log/kolla/telegraf) != "755" ]]; then
    chmod 755 /var/log/kolla/telegraf
fi
