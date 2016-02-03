#!/bin/bash

bridge=$1
port=$2

ovs-vsctl --db=punix:/run/openvswitch/db.sock br-exists $bridge; rc=$?
if [[ $rc == 2 ]]; then
    changed=changed
    ovs-vsctl --no-wait --db=punix:/run/openvswitch/db.sock add-br $bridge
fi

if [[ ! $(ovs-vsctl --db=punix:/run/openvswitch/db.sock list-ports $bridge) =~ $(echo "\<$port\>") ]]; then
    changed=changed
    ovs-vsctl --no-wait --db=punix:/run/openvswitch/db.sock add-port $bridge $port
fi

echo $changed
