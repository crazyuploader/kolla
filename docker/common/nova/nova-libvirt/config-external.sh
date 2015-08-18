#!/bin/bash
SOURCE="/opt/kolla/libvirtd/libvirtd.conf"
TARGET="/etc/libvirtd/libvirtd.conf"
OWNER="libvirt"

if [[ -f "$SOURCE" ]]; then
    cp $SOURCE $TARGET
    chown ${OWNER}: $TARGET
    chmod 0644 $TARGET
fi
