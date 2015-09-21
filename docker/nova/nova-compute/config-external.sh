#!/bin/bash
SOURCE="/opt/kolla/nova-compute/nova.conf"
TARGET="/etc/nova/nova.conf"
OWNER="nova"

if [[ -f "$SOURCE" ]]; then
    cp $SOURCE $TARGET
    chown ${OWNER}: $TARGET
    chmod 0644 $TARGET
fi

SOURCE="/opt/kolla/nova-compute/ceph.client.nova.keyring"
TARGET="/etc/ceph/ceph.client.nova.keyring"
OWNER="nova"

if [[ -f "$SOURCE" ]]; then
    cp $SOURCE $TARGET
    chown ${OWNER}: $TARGET
    chmod 0600 $TARGET
fi

SOURCE="/opt/kolla/nova-compute/ceph.conf"
TARGET="/etc/ceph/ceph.conf"
OWNER="nova"

if [[ -f "$SOURCE" ]]; then
    cp $SOURCE $TARGET
    chown ${OWNER}: $TARGET
    chmod 0600 $TARGET
fi
