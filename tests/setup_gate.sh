#!/bin/bash

set -o xtrace
#set -o errexit
cat /etc/ssh/ssh_config
cat /etc/ssh/sshd_config
ls /etc/sudoers.d/
cat /etc/sudoers
cat /etc/sudoers.d/*


# Just for mandre :)
if [[ ! -f /etc/sudoers.d/jenkins ]]; then
    echo "jenkins ALL=(:docker) NOPASSWD: ALL" | sudo tee /etc/sudoers.d/jenkins
fi

function detect_disk {
    # TODO(SamYaple): This check could be much better, but should work for now
    if [[ $(hostname | grep rax) ]]; then
        export DEV="xvde"
    else
        echo "Assuming this is an hpcloud box"
        export DEV="vdb"
    fi
}

function setup_config {
    # Copy configs
    sudo cp -a etc/kolla /etc/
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
        ssh ${ip} -i /home/jenkins/.ssh/kolla 'sudo mkdir -p /root/.ssh; sudo cp /home/jenkins/.ssh/authorized_keys /root/.ssh/authorized_keys'
    done

    # From now on use the new IdentityFile for connecting to other hosts
    echo "IdentityFile /home/jenkins/.ssh/kolla" >> /home/jenkins/.ssh/config
}

function setup_inventory {
    local counter=0

    echo -e "127.0.0.1\tlocalhost" > /tmp/hosts
    for ip in $(cat /etc/nodepool/{node_private,sub_nodes_private}); do
        : $((counter++))
        echo -e "${ip}\tnode${counter} $(ssh ${ip} hostname)" >> /tmp/hosts
        echo "node${counter}" >> ${INVENTORY}
    done

    sudo chown root: /tmp/hosts
    sudo chmod 644 /tmp/hosts
    sudo mv /tmp/hosts /etc/hosts
}

function setup_ansible {
    INVENTORY=/tmp/kolla/raw_inventory
    mkdir /tmp/kolla

    setup_inventory

    sudo -H pip install "ansible<2" docker-py

    # Record the running state of the environment as seen by the setup module
    ansible all -i ${INVENTORY} -m setup > /tmp/logs/ansible/initial-setup
}

function setup_node {
    detect_disk
    ansible-playbook -i ${INVENTORY} -edocker_dev=${DEV} tests/setup_nodes.yml
}

function setup_logging {
    # This directory is the directory that is copied with the devstack-logs
    # publisher. It must exist at /home/jenkins/workspace/<job-name>/logs
    mkdir logs

    # For ease of access we symlink that logs directory to a known path
    ln -s $(pwd)/logs /tmp/logs
    mkdir -p /tmp/logs/{ansible,build}
}

setup_logging
setup_ssh
setup_ansible
setup_node
setup_config
