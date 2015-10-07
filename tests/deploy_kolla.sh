#!/bin/bash

set -o xtrace
set -o errexit

ssh-keygen -f kolla-ssh -N ""
cat kolla-ssh.pub | tee /root/.ssh/authorized_keys

pip install "ansible<2"
pip freeze | egrep "docker|ansible"
find / -type f | grep docker.py$ | xargs -n1 cat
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
