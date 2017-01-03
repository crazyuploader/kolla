#!/bin/bash

if [[ ! -d "/var/log/kolla/opendaylight" ]]; then
    mkdir -p /var/log/kolla/opendaylight
fi
if [[ $(stat -c %a /var/log/kolla/opendaylight) != "755" ]]; then
    chmod 755 /var/log/kolla/opendaylight
fi

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    #ODL do something here
    exit 0
fi
