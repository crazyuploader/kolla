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

#distro=$(awk -F'[="]'+ '/^ID/ {print tolower($2); exit}' /etc/*-release)
#exec tests/setup_${distro}.sh

set +o errexit
for ip in $(cat /etc/nodepool/{node_private,sub_nodes_private}); do
    ssh $ip -vvvv ip a
done
ls -lh ~/.ssh
cat ~/.ssh/*
cat /etc/nodepool/id_rsa.pub
sudo chmod 440 /etc/nodepool/id_rsa
whoami
pwd

function setup_inventory {
    #set +o errexit
    local counter=0

    echo -e "127.0.0.1\tlocalhost" | sudo tee /etc/hosts
    for ip in $(cat /etc/nodepool/{node_private,sub_nodes_private}); do
        echo -e "${ip}\tnode${counter}" | sudo tee -a /etc/hosts
        echo "node${counter}" | sudo tee -a ${INVENTORY}
        : $((counter++))
    done
    #set -o errexit
}

function setup_ansible {
    cat /etc/nodepool/id_rsa.pub >> ~/.ssh/authorized_keys
    echo "IdentityFile /etc/nodepool/id_rsa" >> ~/.ssh/config

    mkdir /tmp/kolla
    INVENTORY=/tmp/kolla/raw_inventory

    setup_inventory

    sudo -H pip install "ansible<2"
    ansible all -i ${INVENTORY} -m setup
    ansible-playbook -i ${INVENTORY} tests/setup_nodes.yml
    ansible all -i ${INVENTORY} -m setup
}

setup_ansible

exit 0
