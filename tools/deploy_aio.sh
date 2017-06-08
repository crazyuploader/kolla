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
whoami
pwd
ls ~/
set +o errexit
ansible-playbook --become tests/ansible_generate_inventory.yml -vvvv
sudo ansible-playbook --become tests/ansible_generate_inventory.yml -vvv
sudo ansible-playbook tests/ansible_generate_inventory.yml -vvv
set -o errexit
exit 1
export RAW_INVENTORY=/tmp/kolla/raw_inventory
ansible-playbook --become -e type=$KOLLA_TYPE -e base=$KOLLA_BASE tests/ansible_generate_config.yml > /tmp/logs/ansible/generate_config
sudo tools/generate_passwords.py
tools/kolla-ansible -i ${RAW_INVENTORY} bootstrap-servers > /tmp/logs/ansible/bootstrap-servers
ansible -m shell -i ${RAW_INVENTORY} -a "ip l a fake_interface type dummy" all
sudo chmod -R 777 /etc/kolla
tools/kolla-ansible -i ${RAW_INVENTORY} -vvv prechecks > /tmp/logs/ansible/prechecks1
tools/kolla-ansible -i ${RAW_INVENTORY} -vvv deploy > /tmp/logs/ansible/deploy
tools/kolla-ansible -i ${RAW_INVENTORY} -vvv post-deploy > /tmp/logs/ansible/post-deploy

popd
