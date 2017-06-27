#!/bin/bash

bridge=$1
port=$2

ovs-vsctl br-exists $bridge
if [[ $? == 2 ]]; then
    changed=changed
    ovs-vsctl --no-wait add-br $bridge
fi

ip link show $port
if [[ $? == 0 && ! $(ovs-vsctl list-ports $bridge) =~ $(echo "\<$port\>") ]]; then
    changed=changed
    ovs-vsctl --no-wait add-port $bridge $port
fi

echo $changed
