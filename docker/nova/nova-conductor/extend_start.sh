#!/bin/bash

if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    nova-manage db sync
    exit 0
fi

# NOTE(dszumski): This transforms the cell database to the post
# upgrade format. It should be invoked in each cell after
# everything else has been upgraded [1].
# [1] https://docs.openstack.org/nova/latest/user/upgrade.html
if [[ "${!KOLLA_OSM[@]}" ]]; then
    nova-manage db online_data_migrations
    exit 0
fi
