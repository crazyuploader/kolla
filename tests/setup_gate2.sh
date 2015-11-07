#!/bin/bash

set -o xtrace
#set -o errexit

export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

function setup_inventory {
    local counter=0

    echo -e "127.0.0.1\tlocalhost $(hostname)" | sudo tee /etc/hosts
    for ip in $(cat /etc/nodepool/{node_private,sub_nodes_private}); do
        echo -e "${ip}\tnode${counter}" | sudo tee -a /etc/hosts
        echo "node${counter}" | sudo tee -a ${INVENTORY}
        : $((counter++))
    done
}

function setup_ansible {
    mkdir /tmp/kolla
    INVENTORY=/tmp/kolla/raw_inventory

    setup_inventory

    sudo pip install "ansible<2"
    ansible all -i ${INVENTORY} -m setup
    ansible all -i ${INVENTORY} -b -m copy -a "content={{ ansible_hostname }} dest=/etc/hostname"
    ansible all -i ${INVENTORY} -b -m command -a "hostname {{ ansible_hostname }}"
    ansible all -i ${INVENTORY} -b -m copy -a "source=/etc/hosts dest=/etc/hosts"
    ansible all -i ${INVENTORY} -m setup
}

setup_ansible
