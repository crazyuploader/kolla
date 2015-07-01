#!/bin/bash
SOURCE="/opt/kolla/glance/glance-api/glance-registry.conf"
TARGET="/etc/glance/glance-registry"
OWNER="glance"

if [[ -f "$SOURCE" ]]; then
    cp $SOURCE $TARGET
    chown ${OWNER}: $TARGET
    chmod 0644 $TARGET
fi
