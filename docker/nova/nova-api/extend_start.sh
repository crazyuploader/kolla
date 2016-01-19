#!/bin/bash

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    nova-manage db sync
    exit 0
fi

# FIXME: the code in nova-base/Dockerfile.j2 that creates the /var/log/nova
# directory in the image is to be removed
mkdir -p /var/log/nova
chmod 755 /var/log/nova
