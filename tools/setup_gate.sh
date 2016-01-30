#!/bin/bash

set -o xtrace
set -o errexit

# Just for mandre :)
if [[ ! -f /etc/sudoers.d/jenkins ]]; then
    echo "jenkins ALL=(:docker) NOPASSWD: ALL" | sudo tee /etc/sudoers.d/jenkins
fi

function setup_config {
    # generate the config
    tox -e genconfig
    # Copy configs
    sudo cp -a etc/kolla /etc/
}

function detect_distro {
    DISTRO=$(ansible all -i "localhost," -msetup -clocal | awk -F\" '/ansible_os_family/ {print $4}')
}

function setup_ssh {
    # Generate a new keypair that Ansible will use
    ssh-keygen -f /home/jenkins/.ssh/kolla -N ''
    cat /home/jenkins/.ssh/kolla.pub >> /home/jenkins/.ssh/authorized_keys

    # Push the the public key around to all of the nodes
    for ip in $(cat /etc/nodepool/sub_nodes_private); do
        scp /home/jenkins/.ssh/kolla.pub ${ip}:/home/jenkins/.ssh/authorized_keys
        # TODO(SamYaple): Remove this root key pushing once Kolla doesn't
        # require root anymore.
        ssh ${ip} -i /home/jenkins/.ssh/kolla 'sudo mkdir -p /root/.ssh; sudo cp /home/jenkins/.ssh/* /root/.ssh/'
    done

    # From now on use the new IdentityFile for connecting to other hosts
    echo "IdentityFile /home/jenkins/.ssh/kolla" >> /home/jenkins/.ssh/config
}

function setup_inventory {
    local counter=0

    detect_distro
    if [[ "${DISTRO}" == "Debian" ]]; then
        ANSIBLE_CONNECTION_TYPE=ssh
    else
        ANSIBLE_CONNECTION_TYPE=local
    fi

    echo -e "127.0.0.1\tlocalhost" > /tmp/hosts
    for ip in $(cat /etc/nodepool/{node_private,sub_nodes_private}); do
        : $((counter++))
        echo -e "${ip}\tnode${counter} $(ssh ${ip} hostname)" >> /tmp/hosts
        echo "node${counter} ansible_connection=${ANSIBLE_CONNECTION_TYPE}" >> ${RAW_INVENTORY}
    done

    sudo chown root: /tmp/hosts
    sudo chmod 644 /tmp/hosts
    sudo mv /tmp/hosts /etc/hosts
}

function setup_ansible {
    RAW_INVENTORY=/tmp/kolla/raw_inventory
    mkdir /tmp/kolla

    sudo -H pip install "ansible<2" "docker-py>=1.6.0"

    setup_inventory

    # Record the running state of the environment as seen by the setup module
    ansible all -i ${RAW_INVENTORY} -m setup > /tmp/logs/ansible/initial-setup
}

function setup_node {
    ansible-playbook -i ${RAW_INVENTORY} tools/setup_nodes.yml
}

function setup_logging {
    # This directory is the directory that is copied with the devstack-logs
    # publisher. It must exist at /home/jenkins/workspace/<job-name>/logs
    mkdir logs

    # For ease of access we symlink that logs directory to a known path
    ln -s $(pwd)/logs /tmp/logs
    mkdir -p /tmp/logs/{ansible,build}
}

function setup_external_bridge {
    sudo apt-get update
    sudo apt-get install -y bridge-utils

    # Lookup public ip
    NODE_IP=$(cat /etc/nodepool/node)
    NODE_INTERFACE=( $(ip a | awk -F'[: ]+' "/^[0-9]/ {interface = \$2} /${NODE_IP}/ {print interface, \$3}") )

    # If the public ip address is not on this box, then it is a floating ip assigned to the private
    if [[ ! ${!NODE_INTERFACE[@]} ]]; then
        # Lookup private ip
        NODE_IP=$(cat /etc/nodepool/node_private)
        NODE_INTERFACE=( $(ip a | awk -F'[: ]+' "/^[0-9]/ {interface = \$2} /${NODE_IP}/ {print interface, \$3}") )
    fi

    # Add veth to bridge OVS to the Linux bridge
    sudo ip l a veth-external type veth peer name veth-ovs

    # Setup bridge
    sudo brctl addbr external
    sudo brctl addif external veth-external

    # Up all the things
    sudo ip l s external up
    sudo ip l s veth-external up
    sudo ip l s veth-ovs up

    # Switch ip from interface to bridge
    (
        sudo ip a a "${NODE_INTERFACE[1]}" dev external &&
        GATEWAY=$(ip r | awk '/default/ {print $3}') &&
        sudo ip r r default via "${GATEWAY}" dev external &&
        sudo brctl addif external "${NODE_INTERFACE[0]}" &&
        sudo ip a d "${NODE_INTERFACE[1]}" dev "${NODE_INTERFACE[0]}"
    ) &
    wait
}

setup_logging
tools/dump_info.sh
setup_ssh
setup_ansible
setup_node
setup_config


cat /etc/nodepool/sub_nodes_private

ip a
setup_external_bridge
ip a
for ip in $(cat /etc/nodepool/sub_nodes_private); do
    ssh $ip ip a
    ssh $ip "$(typeset -f setup_external_bridge); setup_external_bridge"
    ssh $ip ip a
done

