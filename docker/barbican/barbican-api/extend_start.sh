#!/bin/bash

. /usr/local/bin/kolla_functions

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    barbican-db-manage upgrade
    exit 0
fi

kolla_apache_logs_symlink barbican

# Assume the service runs on top of Apache when user is root
if [[ "$(whoami)" == 'root' ]]; then
    kolla_apache_cleanup
fi
