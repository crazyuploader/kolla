#!/bin/bash

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    nova-manage db sync
    exit 0
fi

mkdir -p /var/log/nova
chown nova:kolla /var/log/nova
chmod 775 /var/log/nova
