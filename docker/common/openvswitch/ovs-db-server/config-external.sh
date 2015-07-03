#!/bin/bash
SOURCE="/opt/kolla/openvswitch/ovs-db-server/conf.db"
TARGET="/etc/openvswitch/conf.db"
OWNER="ovsdb"

if [[ -f "$SOURCE" ]]; then
    cp $SOURCE $TARGET
    chown ${OWNER}: $TARGET
    chmod 0644 $TARGET
fi
