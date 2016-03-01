#!/bin/bash
set -o errexit

if [[ ! -d "/var/log/kolla/manila" ]]; then
    mkdir -p /var/log/kolla/manila
fi
if [[ $(stat -c %a /var/log/kolla/manila) != "755" ]]; then
    chmod 755 /var/log/kolla/manila
fi

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    manila-manage db sync
    exit 0
fi
