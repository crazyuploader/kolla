#!/bin/bash

if [[ ! -d "/var/log/kolla/swift" ]]; then
    mkdir -p /var/log/kolla/swift
fi
if [[ $(stat -c %a /var/log/kolla/swift) != "755" ]]; then
    chmod 755 /var/log/kolla/swift
fi

. /usr/local/bin/kolla_swift_extend_start
