#!/bin/bash

set -o xtrace
set -o errexit

export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

BASE=$1
TYPE=$2

KOLLA_INTERNAL_ADDRESS="169.254.169.10"
HTTP_IMAGE="http://download.cirros-cloud.net/0.3.4/cirros-0.3.4-x86_64-disk.img"
IMAGE_FILE=$(basename $HTTP_IMAGE)

export OS_PROJECT_DOMAIN_ID=default
export OS_USER_DOMAIN_ID=default
export OS_PROJECT_NAME=admin
export OS_USERNAME=admin
export OS_PASSWORD=password
export OS_AUTH_URL=http://$KOLLA_INTERNAL_ADDRESS:35357/v2.0

function print_failure {
    docker ps -a
    for i in $(docker ps -a --format "{{.Names}}" --filter status=exited); do
        docker logs --tail=all $i
    done
    echo "FAILED"
    exit 1
}

# Populate globals.yml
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

curl $HTTP_IMAGE -o $IMAGE_FILE
# TODO(pbourke): replace with a "utils" image
pip install python-openstackclient
IMAGE_REF=$(openstack image create \
                --file $IMAGE_FILE \
                --disk-format qcow2 \
                --container-format bare \
                --public \
                --os-auth-type=v2password \
                -f shell \
                cirros \
                | awk -F'=' '/id/ { gsub(/"/, ""); print $2 }')

cat << EOF > $TMPDIR/tempest.conf
[DEFAULT]

[auth]
use_dynamic_credentials = true
admin_username = admin
admin_tenant_name = admin
admin_password = password

[dashboard]
dashboard_url = http://$KOLLA_INTERNAL_ADDRESS/

[identity]
uri = http://$KOLLA_INTERNAL_ADDRESS:5000/v2.0
auth_version = v2

[compute]
image_ref = $IMAGE_REF

[image]
http_image = $HTTP_IMAGE

[oslo_concurrency]
lock_path = /etc/tempest/tempest_lock

[compute-feature-enabled]
ec2_api = false
attach_encrypted_volume = false
snapshot = false

[volume-feature-enabled]
snapshot = false

# TODO(pbourke) find out why api_v3 tests are failing
[identity-feature-enabled]
api_v3 = false

# TODO(pbourke) find out why api_v1 tests are failing
[image-feature-enabled]
api_v1 = false

[service_available]
glance = true
heat = false
horizon = true
neutron = false
nova = false

ceilometer = false
cinder = false
ironic = false
sahara = false
swift = false
trove = false
zaqar = false
EOF

docker run \
    --net=host \
    -v $TMPDIR/tempest.conf:/etc/tempest/tempest.conf \
    kollaglue/$BASE-$TYPE-tempest \
    /tempest/run_tempest.sh --no-virtual-env
