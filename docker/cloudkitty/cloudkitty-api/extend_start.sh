#!/bin/bash

. /usr/local/bin/kolla_functions

kolla_apache_cleanup

kolla_apache_logs_symlink cloudkitty

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    cloudkitty-dbsync upgrade
    cloudkitty-storage-init
    exit 0
fi
