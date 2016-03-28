#!/bin/bash

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    echo "---> Change permission for /var/lib/etcd"
    sudo chown etcd: /var/lib/etcd/
    exit 0
fi
