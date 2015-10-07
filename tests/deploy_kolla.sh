#!/bin/bash

set -o xtrace
set -o errexit

ssh-keygen -f kolla-ssh -N ""
cat kolla-ssh.pub | tee /root/.ssh/authorized_keys

pip install -U "ansible<2"
pip freeze | grep docker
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

ansible-playbook -e@/etc/kolla/globals.yml -e@/etc/kolla/passwords.yml -i ansible/inventory/all-in-one ansible/site.yml
