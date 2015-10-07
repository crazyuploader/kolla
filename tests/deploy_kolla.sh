#!/bin/bash

set -o xtrace
set -o errexit

ssh-keygen -f kolla-ssh -N ""
cat kolla-ssh.pub | tee /root/.ssh/authorized_keys

pip install "ansible<2"
#wget https://github.com/ansible/ansible-modules-core/blob/79e253053a92fbb2a98afb1fb95ff1dee0897425/cloud/docker/docker.py
#cp -av docker.py /usr/local/lib/python2.7/dist-packages/ansible/modules/core/cloud/docker/docker.py
ansible --version

cp -av etc/kolla /etc/

cat << EOF > /etc/kolla/globals.yml
---
kolla_base_distro: "ubuntu"
kolla_install_type: "source"
kolla_internal_address: "169.254.169.10"
docker_pull_policy: "missing"
network_interface: "eth0"
neutron_external_interface: "fake_interface"
EOF

tools/kolla-ansible deploy
