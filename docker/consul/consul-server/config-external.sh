#!/bin/bash
SOURCE="/opt/kolla/consul/consul.json"
TARGET="/etc/consul/consul.json"
OWNER="root"

if [[ -f "$SOURCE" ]]; then

    echo "make consul etc"

    mkdir /etc/consul/
    cp -f $SOURCE $TARGET
    chown ${OWNER}: $TARGET
    chmod 0644 $TARGET
fi
