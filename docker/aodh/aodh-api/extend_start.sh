#!/bin/bash

. /usr/local/bin/kolla_functions

kolla_apache_cleanup
kolla_apache_logs_symlink aodh

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    aodh-dbsync
    exit 0
fi
