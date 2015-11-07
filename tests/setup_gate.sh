#!/bin/bash

set -o xtrace
set -o errexit

export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

# TODO(SamYaple): This check could be much better, but should work for now
if [[ $(hostname | grep rax) ]]; then
    export DEV="xvde"
else
    echo "Assuming this is an hpcloud box"
    export DEV="vdb"
fi

# Just for mandre :)
if [[ ! -f /etc/sudoers.d/jenkins ]]; then
    echo "jenkins ALL=(:docker) NOPASSWD: ALL" | sudo tee /etc/sudoers.d/jenkins
fi

# This creates a logs directory for the devstack logs publisher
mkdir logs
# We symlink the logs dir to a known location
ln -s $(pwd)/logs /tmp/logs

function setup_external_bridge {
sudo apt-get update
sudo apt-get install bridge-utils

    # Lookup public ip
    NODE_IP=$(cat /etc/nodepool/node)
    NODE_INTERFACE=( $(ip a | awk -F'[: ]+' "/^[0-9]/ {interface = \$2} /$NODE_IP/ {print interface, \$3}") )

    # If the public ip address is not on this box, then it is a floating ip assigned to the private
    if [[ ! ${!NODE_INTERFACE[@]} ]]; then
        # Lookup private ip
        NODE_IP=$(cat /etc/nodepool/node_private)
        NODE_INTERFACE=( $(ip a | awk -F'[: ]+' "/^[0-9]/ {interface = \$2} /$NODE_IP/ {print interface, \$3}") )
    fi

    # Add veth to bridge OVS to the Linux bridge
    sudo ip l a veth-external type veth peer name veth-ovs

    # Setup bridge
    sudo brctl addbr external
    sudo brctl addif external ${NODE_INTERFACE}
    sudo brctl addif external veth-external

    # Up all the things
    sudo ip l s dev external up
    sudo ip l s veth-external up
    sudo ip l s veth-ovs up

    # Switch ip from interface to bridge
    sudo ip a a ${NODE_INTERFACE[1]} dev external
    #sudo ip a d ${NODE_INTERFACE[1]} dev ${NODE_INTERFACE}
}

ip a

setup_external_bridge

ip a

for ip in $(cat /etc/nodepool/sub_nodes_private); do
    ssh $ip ip a
    ssh $ip "$(typeset -f setup_external_bridge); setup_external_bridge"
    ssh $ip ip a
done

sudo -H pip install "ansible<2"

ansible all -m setup
