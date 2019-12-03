#!/bin/bash

. /usr/local/bin/kolla_functions

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    freezer-manage db update
    exit 0
fi

kolla_apache_logs_symlink freezer
kolla_apache_cleanup
