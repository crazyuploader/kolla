#!/bin/bash

set -o xtrace
set -o errexit

# Enable unbuffered output for Ansible in Jenkins.
export PYTHONUNBUFFERED=1

# Set registry image occording to arch.
# Default arch is amd64
image_name=registry:2
arch=$(uname -m)
if [[ ${arch} == aarch64 ]]; then
    image_name=linaro/registry:2
fi

function setup_registry {
    sudo mkdir /opt/kolla_registry
    sudo chmod -R 644 /opt/kolla_registry
    docker run -d -p 4000:5000 --restart=always -v /opt/kolla_registry/:/var/lib/registry --name registry ${image_name}
}

setup_registry


# debug
df -h
lsblk
uname -a
ip link
exit 1
