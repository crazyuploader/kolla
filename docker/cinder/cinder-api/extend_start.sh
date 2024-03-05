#!/bin/bash
set -o errexit

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    cinder-manage db sync
    exit 0
fi

if [[ "${!KOLLA_OSM[@]}" ]]; then
    cinder-manage db online_data_migrations
    exit 0
fi

. /usr/local/bin/kolla_httpd_setup

# Executing the script here is safe, as it won't
# actually run unless ENABLE_CADF is defined or set to true.
kolla-cadf-configure
