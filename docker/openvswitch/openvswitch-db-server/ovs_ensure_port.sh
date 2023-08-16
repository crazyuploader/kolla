#!/bin/bash
set -o errexit

bridge=$1
port=$2

if ! ip link show $port; then
    # fail when device doesn't exist
    exit 1
fi

if ! ovs-vsctl br-exists $bridge; then
    # fail when bridge doesn't exist
    exit 1
fi

if [[ ! $(ovs-vsctl list-ports $bridge) =~ $(echo "\<$port\>") ]]; then
    changed=changed
    ovs-vsctl --no-wait add-port $bridge $port
fi

echo $changed
