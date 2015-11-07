#!/bin/bash

set -o xtrace
set -o errexit

export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

function setup_external_bridge {
    apt-get update
    apt-get install bridge-utils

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
    ip l a veth-external type veth peer name veth-ovs

    # Setup bridge
    brctl addbr external
    #brctl addif external ${NODE_INTERFACE}
    brctl addif external veth-external

    # Up all the things
    ip l s dev external up
    ip l s veth-external up
    ip l s veth-ovs up

    # Switch ip from interface to bridge
    ip a a ${NODE_INTERFACE[1]} dev external
    #ip a d ${NODE_INTERFACE[1]} dev ${NODE_INTERFACE}
}

ip a

setup_external_bridge

ip a

for ip in $(cat /etc/nodepool/sub_nodes_private); do
    sudo -u jenkins ssh $ip ip a
    sudo -u jenkins ssh $ip "$(typeset -f setup_external_bridge); sudo setup_external_bridge"
    sudo -u jenkins ssh $ip ip a
done

#pip install "ansible<2"

#ansible all -m setup
