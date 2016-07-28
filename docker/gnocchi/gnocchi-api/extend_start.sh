#!/bin/bash

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    gnocchi-upgrade --logfile /var/log/kolla/gnocchi/gnocchi-upgrade.log
    exit 0
fi
