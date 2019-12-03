#!/bin/bash

. /usr/local/bin/kolla_functions

kolla_apache_cleanup
kolla_apache_logs_symlink vitrage

if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    vitrage-dbsync
    exit 0
fi
