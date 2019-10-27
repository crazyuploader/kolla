#!/bin/bash

nb_remote_addr=$1
nb_remote_port=$2

# Use ovn-ctl script to start ovn NB db server as it
# takes care of creating the db file from the schema
# file if the db file is not present. It also takes care
# of updating the db file if the schema file is updated.

# Check for the presence of ovn-ctl script in two locations.
# If latest OVN is used (post split from openvswitch),
# then the new location for the ovn-ctl script is
# is - /usr/share/ovn/scripts/ovn-ctl. Otherwise it is
# /usr/share/openvswitch/scripts/ovn-ctl.

if [[ -f "/usr/share/openvswitch/scripts/ovn-ctl" ]]; then
    set /usr/share/openvswitch/scripts/ovn-ctl --no-monitor
elif [[  -f "/usr/share/ovn/scripts/ovn-ctl" ]]; then
    set /usr/share/ovn/scripts/ovn-ctl --no-monitor
else
    exit 1
fi

if [ "$nb_remote_addr" != "" ]; then
    set $@ --db-nb-create-insecure-remote=yes --db-nb-addr=${nb_remote_addr}

    if [ "$nb_remote_port" != "" ]; then
        set $@ --db-nb-port=${nb_remote_port}
    fi
fi

$@ run_nb_ovsdb

