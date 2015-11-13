#!/bin/bash

sudo mkdir -p "/run/openvswitch"
sudo chown openvswitch: /run/openvswitch
if [[ ! -e "/etc/openvswitch/conf.db" ]]; then
    ovsdb-tool create "/etc/openvswitch/conf.db"
fi
