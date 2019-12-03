#!/bin/bash

. /usr/local/bin/kolla_functions

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    cyborg-dbsync
    exit 0
fi

kolla_apache_logs_symlink cyborg

kolla_apache_cleanup
