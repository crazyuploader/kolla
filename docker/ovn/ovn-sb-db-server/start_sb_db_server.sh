#!/bin/bash

sb_remote_addr=$1
sb_remote_port=$2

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