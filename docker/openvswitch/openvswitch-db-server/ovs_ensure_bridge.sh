#!/bin/bash
set -o errexit

bridge=$1

ovs-vsctl br-exists $bridge || if [[ $? -eq 2 ]]; then
    changed=changed
    ovs-vsctl --no-wait add-br $bridge
fi

echo $changed
