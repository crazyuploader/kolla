#!/bin/bash
SOURCE="/opt/kolla/cinder-volume/cinder.conf"
TARGET="/etc/cinder/cinder.conf"
OWNER="cinder"

if [[ -f "$SOURCE" ]]; then
    cp $SOURCE $TARGET
    chown ${OWNER}: $TARGET
    chmod 0644 $TARGET
fi

SOURCE="/opt/kolla/cinder-volume/ceph.client.cinder.keyring"
TARGET="/etc/ceph/ceph.client.cinder.keyring"
OWNER="cinder"

if [[ -f "$SOURCE" ]]; then
    cp $SOURCE $TARGET
    chown ${OWNER}: $TARGET
    chmod 0600 $TARGET
fi

SOURCE="/opt/kolla/cinder-volume/ceph.conf"
TARGET="/etc/ceph/ceph.conf"
OWNER="cinder"

if [[ -f "$SOURCE" ]]; then
    cp $SOURCE $TARGET
    chown ${OWNER}: $TARGET
    chmod 0600 $TARGET
fi
