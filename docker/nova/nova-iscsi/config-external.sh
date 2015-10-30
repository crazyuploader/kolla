#!/bin/bash
SOURCE="/opt/kolla/nova-iscsid/iscsid.conf"
TARGET="/etc/iscsi/iscsid.conf"
OWNER="root"

if [[ -f "$SOURCE" ]]; then
    cp $SOURCE $TARGET
    chown ${OWNER}: $TARGET
    chmod 0644 $TARGET
fi
