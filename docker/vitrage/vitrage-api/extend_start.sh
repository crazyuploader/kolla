#!/bin/bash

if [[ ! -d "/var/log/kolla/vitrage-api" ]]; then
    mkdir -p /var/log/kolla/vitrage-api
fi

if [[ $(stat -c %a /var/log/kolla/vitrage-api) != "755" ]]; then
    chmod 755 /var/log/kolla/vitrage-api
fi

. /usr/local/bin/kolla_vitrage-api_extend_start
