#!/bin/bash

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    if [[ $(stat -c %U:%G /var/lib/nova) != "nova:nova" ]]; then
        sudo chown nova: /var/lib/nova/
    fi
    if [[ $(stat -c %a /var/lib/nova) != "755" ]]; then
        sudo chmod 755 /var/lib/nova/
    fi

    mkdir -p /var/lib/nova/instances

    if [[ $(stat -c %U:%G /var/lib/nova/instances) != "nova:nova" ]]; then
        sudo chown nova: /var/lib/nova/instances/
    fi
    if [[ $(stat -c %a /var/lib/nova/instances) != "755" ]];then
        sudo chmod 755 /var/lib/nova/instances/
    fi
    exit 0
fi
