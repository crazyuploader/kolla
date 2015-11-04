#!/bin/bash

set -o xtrace
set -o errexit

export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

function create_keys {
    # Setup ssh key as required
    ssh-keygen -f /root/.ssh/id_rsa -N ""
    cat /root/.ssh/id_rsa.pub | tee /root/.ssh/authorized_keys
}

function install_deps {
    # Install Ansible and docker-py
    pip install "ansible<2" docker-py
    pip freeze | egrep "docker|ansible"
}

function copy_configs {
    # Copy configs
    cp -a etc/kolla /etc/
}

sudo -H create_keys
sudo -H install_deps
sudo -H copy_configs

# Link the logs directory into root
sudo -H ln -s /root/logs logs
