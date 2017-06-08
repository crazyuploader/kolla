#!/bin/bash

set -o xtrace
set -o errexit

export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

export KOLLA_BASE=$1
export KOLLA_TYPE=$2
export KOLLA_ANSIBLE_DIR=$(mktemp -d)

cat > /tmp/clonemap <<EOF
clonemap:
 - name: openstack/kolla-ansible
   dest: ${KOLLA_ANSIBLE_DIR}
EOF

/usr/zuul-env/bin/zuul-cloner -m /tmp/clonemap --workspace "$(pwd)" \
    --cache-dir /opt/git git://git.openstack.org \
    openstack/kolla-ansible

pushd "${KOLLA_ANSIBLE_DIR}"

# Copy configs
sudo cp -a etc/kolla /etc/
# Generate passwords
sudo ansible-playbook --become tests/ansible_generate_inventory.yml

export RAW_INVENTORY=/tmp/kolla/raw_inventory
sudo ansible-playbook -i ${RAW_INVENTORY} --become -e type=$KOLLA_TYPE -e base=$KOLLA_BASE tests/ansible_generate_config.yml -vvv > /tmp/logs/ansible/generate_config
sudo tools/generate_passwords.py
set +o errexit
cat /etc/systemd/system/docker.service.d/kolla.conf
sudo tools/kolla-ansible -i ${RAW_INVENTORY} bootstrap-servers -e docker_registry=$(cat /etc/nodepool/primary_node_private):4000 -e docker_storage_driver=overlay2 -vvvv > /tmp/logs/ansible/bootstrap-servers
cat /etc/systemd/system/docker.service.d/kolla.conf
sudo journalctl -xe --no-pager
set -o errexit
sudo ansible --become -m shell -i ${RAW_INVENTORY} -a "ip l a fake_interface type dummy" all
sudo chmod -R 777 /etc/kolla
sudo tools/kolla-ansible -i ${RAW_INVENTORY} -vvv prechecks > /tmp/logs/ansible/prechecks1
sudo tools/kolla-ansible -i ${RAW_INVENTORY} -vvv deploy > /tmp/logs/ansible/deploy
sudo tools/kolla-ansible -i ${RAW_INVENTORY} -vvv post-deploy > /tmp/logs/ansible/post-deploy

popd
