#!/bin/bash

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    sudo chown nova:kolla /var/lib/nova/
    sudo chmod 775 /var/lib/nova/
    mkdir -p /var/lib/nova/instances
    # Only update permissions if permissions need to be updated
    if [[ $(stat -c %U:%G /var/lib/nova/instances) != "nova:kolla" ]]; then
        sudo chown nova:kolla /var/lib/nova/instances
    fi
    if [[ $(stat -c %a /var/lib/nova/instances) != "775" ]]; then
        sudo chmod 775 /var/lib/nova/instances
    fi

    exit 0
fi
