#!/bin/bash

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    sudo chown nova: /var/lib/nova/
    mkdir /var/lib/nova/instances
    exit 0
fi

if [[ ! -e "/var/log/nova" ]]; then
    mkdir -p /var/log/nova
fi
if [[ $(stat -c %a /var/log/nova) != "755" ]]; then
    chmod 755 /var/log/nova
fi
