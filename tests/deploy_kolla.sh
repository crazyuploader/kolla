#!/bin/bash

set -o xtrace
set -o errexit

ip l a fake_interface type dummy
ip a

ssh-keygen -f kolla-ssh -N ""
cat kolla-ssh.pub | tee /root/.ssh/authorized_keys

PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

curl https://bootstrap.pypa.io/get-pip.py -o get-pip.py
python get-pip.py
pip install "ansible<2" docker-py
pip freeze | egrep "docker|ansible"
cp -a etc/kolla /etc/

cat << EOF > /etc/kolla/globals.yml
---
kolla_base_distro: "ubuntu"
kolla_install_type: "source"
kolla_internal_address: "169.254.169.10"
docker_pull_policy: "missing"
network_interface: "eth0"
neutron_external_interface: "fake_interface"
EOF

tools/kolla-ansible deploy || true

ip a
docker ps -a
docker logs rabbitmq

docker exec rabbitmq cat /var/log/rabbitmq/startup_err /var/log/rabbitmq/startup_log

false
