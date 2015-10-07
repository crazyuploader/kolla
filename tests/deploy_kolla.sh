#!/bin/bash

set -o xtrace
set -o errexit

ssh-keygen -f kolla-ssh -N ""
cat kolla-ssh.pub | tee /root/.ssh/authorized_keys

pip install -U pip
pip install wheel
pip uninstall -y docker-py

pip install "ansible<2" docker-py
pip freeze | egrep "docker|ansible"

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
