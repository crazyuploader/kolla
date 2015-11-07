#!/bin/bash

set -o xtrace
#set -o errexit

#export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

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

function setup_configs {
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
    done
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

    sudo chmod 644 /tmp/hosts
    sudo mv /tmp/hosts /etc/hosts
}

function setup_ansible {
    mkdir /tmp/kolla
    INVENTORY=/tmp/kolla/raw_inventory

    setup_inventory

    sudo -H pip install "ansible<2" docker-py virtualenv
    ansible all -i ${INVENTORY} -m setup > /tmp/logs/ansible/initial-setup
}

function setup_nodes {
    detect_disk
    ansible-playbook -i ${INVENTORY} -edocker_dev=${DEV} tests/setup_nodes.yml
}

function setup_logging {
    mkdir logs
    ln -s $(pwd)/logs /tmp/logs
    mkdir -p /tmp/logs/{ansible,build}
}

setup_logging
setup_ssh
setup_ansible
setup_nodes
setup_configs
env > /tmp/logs/environment-first

tox -v -e deploy-multinode-images-ubuntu-source
cat /home/jenkins/workspace/experimental-kolla-dsvm-deploy-multinode-images-ubuntu-source/.tox/deploy-multinode-images-ubuntu-source/bin/pip
/home/jenkins/workspace/experimental-kolla-dsvm-deploy-multinode-images-ubuntu-source/.tox/deploy-multinode-images-ubuntu-source/bin/pip install -v -U -r/home/jenkins/workspace/experimental-kolla-dsvm-deploy-multinode-images-ubuntu-source/requirements.txt -r/home/jenkins/workspace/experimental-kolla-dsvm-deploy-multinode-images-ubuntu-source/test-requirements.txt
cp /home/jenkins/workspace/experimental-kolla-dsvm-deploy-multinode-images-ubuntu-source/.tox/deploy-multinode-images-ubuntu-source/log/* /tmp/logs/

PATH="/home/jenkins/workspace/experimental-kolla-dsvm-deploy-multinode-images-ubuntu-source/.tox/deploy-multinode-images-ubuntu-source:$PATH"
/home/jenkins/workspace/experimental-kolla-dsvm-deploy-multinode-images-ubuntu-source/.tox/deploy-multinode-images-ubuntu-source/bin/pip install -v -U -r/home/jenkins/workspace/experimental-kolla-dsvm-deploy-multinode-images-ubuntu-source/requirements.txt -r/home/jenkins/workspace/experimental-kolla-dsvm-deploy-multinode-images-ubuntu-source/test-requirements.txt

env > /tmp/logs/environment-second
find / 2>&1 > /tmp/logs/find_output
echo test
exit 1
