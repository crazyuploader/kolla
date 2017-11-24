#!/bin/bash

sudo chown -R swift:swift /srv/node

mkdir -p /var/lib/swift/lock

if [[ $(stat -c %U:%G /var/lib/swift/lock) != "swift:swift" ]]; then
    sudo chown swift: /var/lib/swift/lock
fi
