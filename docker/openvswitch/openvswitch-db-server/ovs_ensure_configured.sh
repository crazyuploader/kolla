#!/bin/bash

bridge=$1
port=$2
ovs_datapath=${3:-"system"}
interface_type=""

ovs-vsctl br-exists $bridge; rc=$?
if [[ $rc == 2 ]]; then
    changed=changed
    ovs-vsctl --no-wait add-br $bridge -- set bridge $bridge datapath_type=$ovs_datapath
fi

if [[ ! $(ovs-vsctl list-ports $bridge) =~ $(echo "\<$port\>") ]]; then
    changed=changed
    cmd="ovs-vsctl --no-wait add-port $bridge $port"
    [[ "$ovs_datapath" == "netdev" ]] && cmd="$cmd -- set interface $port type=dpdk"
    $cmd
fi

echo $changed
