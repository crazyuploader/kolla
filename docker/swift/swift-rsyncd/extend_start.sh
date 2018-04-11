#!/bin/bash

sudo chown -R swift:swift /srv/node
mkdir -p /var/lib/swift/lock

# Migrate swift database and exit if KOLLA_UPGRADE variable is set.
if [[ "${!KOLLA_UPGRADE[@]}" ]]; then
        echo "Stop background Swift jobs"
        swift-init rest stop
        echo "Gracefully Shutdown all Swift storage processes"
        swift-init {account|container|object} shutdown
        echo "Start the new storage services"
        swift-init {account|container|object} start
        echo "Start the background processes"
        swift-init rest start
    exit
fi

