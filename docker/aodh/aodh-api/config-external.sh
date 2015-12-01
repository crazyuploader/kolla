#!/bin/bash
SOURCE="/var/lib/kolla/aodh/aodh.conf"
TARGET="/etc/aodh/aodh.conf"
OWNER="aodh"

if [[ -f "$SOURCE" ]]; then
    cp $SOURCE $TARGET
    chown ${OWNER}: $TARGET
    chmod 0644 $TARGET
fi
