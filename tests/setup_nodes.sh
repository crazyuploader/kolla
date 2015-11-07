#!/bin/bash

function find_interfaces {
    # Lookup public ip
    NODE_IP=$(cat /etc/nodepool/node)
    NODE_INTERFACE=( $(ip a | awk -F'[: ]+' "/^[0-9]/ {interface = \$2} /${NODE_IP}\// {print interface, \$3}") )

    # If the public ip address is not on this box, then it is a floating ip assigned to the private
    if [[ ! ${!NODE_INTERFACE[@]} ]]; then
        # Lookup private ip
        NODE_IP=$(cat /etc/nodepool/node_private)
        NODE_INTERFACE=( $(ip a | awk -F'[: ]+' "/^[0-9]/ {interface = \$2} /${NODE_IP}\// {print interface, \$3}") )
    fi
}

function setup_networking {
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
