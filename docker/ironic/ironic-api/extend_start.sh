#!/bin/bash

. /usr/local/bin/kolla_functions

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    ironic-dbsync upgrade
    ironic-dbsync online_data_migrations
    exit 0
fi

if [[ "${!KOLLA_UPGRADE[@]}" ]]; then
    ironic-dbsync upgrade
    exit 0
fi

if [[ "${!KOLLA_OSM[@]}" ]]; then
    ironic-dbsync online_data_migrations
    exit 0
fi

# Assume the service runs on top of Apache when user is root
if [[ "$(whoami)" == 'root' ]]; then
    kolla_apache_cleanup
fi

kolla_apache_logs_symlink ironic
