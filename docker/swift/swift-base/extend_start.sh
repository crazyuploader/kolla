#!/bin/bash

if [[ ! -d "/var/log/kolla/swift" ]]; then
    mkdir -p /var/log/kolla/swift
fi
if [[ $(stat -c %U:%G /var/log/kolla/swift) != "swift:kolla" ]]; then
    chown swift:kolla /var/log/kolla/swift
fi
if [[ $(stat -c %a /var/log/kolla/swift) != "755" ]]; then
    chmod 755 /var/log/kolla/swift
fi

if [[ ! -d "/var/lib/swift" ]]; then
    mkdir -p /var/lib/swift
fi
if [[ $(stat -c %U:%G /var/lib/swift) != "swift:kolla" ]]; then
    chown swift:kolla /var/lib/swift
fi
if [[ $(stat -c %a /var/lib/swift) != "755" ]]; then
    chmod 755 /var/lib/swift
fi

. /usr/local/bin/kolla_swift_extend_start
