#!/bin/bash

if [[ ! -d "/opt/cni/bin" ]]; then
    mkdir -p /opt/cni/bin
fi
if [[ $(stat -c %U:%G /opt/cni/bin) != "zun:kolla" ]]; then
    chown zun:kolla /opt/cni/bin
fi
if [[ $(stat -c %a /opt/cni/bin) != "755" ]]; then
    chmod 755 /opt/cni/bin
fi

cp /usr/local/bin/zun-cni /opt/cni/bin/zun-cni
chmod 755 /opt/cni/bin/zun-cni
