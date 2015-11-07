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

function setup_ssh {
    cp /etc/nodepool/id_rsa{,.pub} /home/jenkins/.ssh/
    cat /home/jenkins/.ssh/id_rsa.pub >> /home/jenkins/.ssh/authorized_keys
    chmod 0600 /home/jenkins/.ssh/id_rsa
    for ip in $(cat /etc/nodepool/sub_nodes_private); do
        scp /etc/nodepool/id_rsa.pub ${ip}:/home/jenkins/.ssh/authorized_keys
    done
}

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
    mkdir /tmp/kolla
    INVENTORY=/tmp/kolla/raw_inventory

    setup_inventory

    sudo -H pip install "ansible<2"
    ansible all -vvvv -i ${INVENTORY} -m setup
    ansible-playbook -i ${INVENTORY} tests/setup_nodes.yml
    ansible all -i ${INVENTORY} -m setup
}

setup_ssh
setup_ansible

exit 0
