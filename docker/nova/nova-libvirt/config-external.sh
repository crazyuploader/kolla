#!/bin/bash
SOURCE="/opt/kolla/nova-libvirt/libvirtd.conf"
TARGET="/etc/libvirt/libvirtd.conf"
OWNER="root"

if [[ -f "$SOURCE" ]]; then
    cp $SOURCE $TARGET
    chown ${OWNER}: $TARGET
    chmod 0644 $TARGET
fi

SOURCE="/opt/kolla/nova-libvirt/secrets"
TARGET="/etc/libvirt/secrets"
OWNER="root"

if [[ -e "$SOURCE" ]]; then
    cp -a $SOURCE $TARGET
    chown -R ${OWNER}: $TARGET
    chmod -R 0644 $TARGET
fi

SOURCE="/opt/kolla/nova-libvirt/ceph.conf"
TARGET="/etc/ceph/ceph.conf"
OWNER="root"

if [[ -f "$SOURCE" ]]; then
    cp $SOURCE $TARGET
    chown ${OWNER}: $TARGET
    chmod 0644 $TARGET
fi
