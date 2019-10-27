#!/bin/bash

sb_remote_addr=$1
sb_remote_port=$2

# Use ovn-ctl script to start ovn SB db server as it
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

if [ "$sb_remote_addr" != "" ]; then
    set $@ --db-sb-create-insecure-remote=yes --db-sb-addr=${sb_remote_addr}

    if [ "$sb_remote_port" != "" ]; then
        set $@ --db-sb-port=${sb_remote_port}
    fi
fi

$@ run_sb_ovsdb

