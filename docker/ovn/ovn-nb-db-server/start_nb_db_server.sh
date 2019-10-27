#!/bin/bash

nb_remote_addr=$1
nb_remote_port=$2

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