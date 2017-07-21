#!/bin/bash

if [[ ! -d "/var/log/kolla/redis" ]]; then
    mkdir -p /var/log/kolla/redis
fi

if [[ $(stat -c %a /var/log/kolla/mongodb) != "755" ]]; then
    chmod 755 /var/log/kolla/redis
fi

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    sudo chown redis: /var/lib/redis/
    exit 0
fi
