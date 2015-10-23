#!/bin/bash

set -o xtrace
set -o errexit

export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

function print_failure {
    docker ps -a
    docker logs bootstrap_keystone
    echo "FAILED"
    exit 1
}

BASE=$1
TYPE=$2
KOLLA_INTERNAL_ADDRESS="169.254.169.10"

# Setup ssh key as required
ssh-keygen -f kolla-ssh -N ""
cat kolla-ssh.pub | tee /root/.ssh/authorized_keys

# Install Ansible and docker-py
pip install "ansible<2" docker-py
pip freeze | egrep "docker|ansible"

# Setup configs
cp -a etc/kolla /etc/
cat << EOF > /etc/kolla/globals.yml
---
kolla_base_distro: "$BASE"
kolla_install_type: "$TYPE"
kolla_internal_address: "$KOLLA_INTERNAL_ADDRESS"

docker_pull_policy: "missing"
docker_restart_policy: "no"

network_interface: "eth0"
neutron_external_interface: "fake_interface"
EOF

# Create dummy interface for neutron
if [[ "$(ip a | grep fake_interface)" == "" ]]; then
    ip l a fake_interface type dummy
fi

# Actually do the deployment
tools/kolla-ansible deploy || print_failure

# TODO(SamYaple): Actually validate that all containers are started
docker ps -a

cat << EOF > $TMPDIR/tempest.conf
[DEFAULT]

[auth]
use_dynamic_credentials = true
admin_username = admin
admin_tenant_name = admin
admin_password = password

[compute-feature-enabled]
ec2_api = false

[identity]
uri = http://$KOLLA_INTERNAL_ADDRESS:5000/v2.0
auth_version = v2

[identity-feature-enabled]
api_v3 = false

[oslo_concurrency]
lock_path = /etc/tempest/tempest_lock

[service_available]
boto = false
cinder = false
swift = false
ceilometer = false
EOF

docker run -it \
    -v $TMPDIR/tempest.conf:/etc/tempest/tempest.conf \
    kollaglue/$BASE-$TYPE-tempest \
    /tempest/run_tempest.sh --no-virtual-env
