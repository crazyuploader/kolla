#!/bin/bash

if [[ ! -d "/var/log/kolla/gnocchi" ]]; then
    mkdir -p /var/log/kolla/gnocchi
fi
if [[ $(stat -c %a /var/log/kolla/gnocchi) != "755" ]]; then
    chmod 755 /var/log/kolla/gnocchi
fi

source /usr/local/bin/kolla_gnocchi_extend_start

