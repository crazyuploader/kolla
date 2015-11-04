#!/bin/bash

set -o xtrace
set -o errexit

export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

function print_summary {
    # TODO(SamYaple): Actually validate that all containers are started
    for group in compute control network storage; do
        for i in {01..03}; do
            echo ===============
            echo kolla_${group}${1}
            docker exec -it kolla_${group}${1} docker ps -a
            echo
        done
    done
}

function clone_docker {
    # Taking advantage of the snapshot functionality of Docker we can do some
    # fancy stuff here to not require a registry and still have many seperate
    # docker daemons running with the same images
    dind_containers=( $(docker ps -a --no-trunc | awk '/kolla_*/ {print $1}') )
    btrfs_subvolumes=( $(btrfs su li -a /var/lib/docker | sed -e 's|<FS_TREE>|/var/lib|g' | awk '!/docker$/ {print $(NF)}') )

    for container in ${dind_containers[@]}; do
        btrfs subvolume snapshot /var/lib/docker /var/lib/docker/btrfs/subvolumes/${container}/var/lib/docker
        rmdir /var/lib/docker/btrfs/subvolumes/${container}/var/lib/docker/btrfs/subvolumes/*
        for subvolume in ${btrfs_subvolumes[@]}; do
            btrfs subvolume snapshot ${subvolume} /var/lib/docker/btrfs/subvolumes/${container}${subvolume} &
        done
        wait
        touch /var/lib/docker/btrfs/subvolumes/${container}/kolla_dind_ready
    done
}

function setup_container {
    local group
    local num
    local ip

    group=$1
    num=$2
    ip=$3

    docker run -d -t --net=none --privileged -e SSH_PUB="$(cat ~/.ssh/kolla-ssh.pub)" --name kolla_${group}${num} -v /lib/modules:/lib/modules:ro kollaglue/ubuntu-source-dind
    ./pipework br_kolla_mgmt -i network -l ${group}${num}_mgmt kolla_${group}${num} 10.10.10.${ip}/24
    ./pipework br_kolla_neutron -i neutron -l ${group}${num}_neutron kolla_${group}${num} 169.254.0.0/32
}

function print_failure {
    print_summary
    echo "FAILED"
    exit 1
}

# Populate globals.yml
cat << EOF > /etc/kolla/globals.yml
---
kolla_base_distro: "$1"
kolla_install_type: "$2"
kolla_internal_address: "10.10.10.10"
docker_pull_policy: "missing"
docker_restart_policy: "no"
network_interface: "network"
neutron_external_interface: "neutron"
EOF

# Setup ssh config
cat << EOF > ~/.ssh/config
Host *
    StrictHostKeyChecking no
    UserKnownHostsFile=/dev/null

Host control01
    Hostname 10.10.10.101

Host control02
    Hostname 10.10.10.102

Host control03
    Hostname 10.10.10.103

Host compute01
    Hostname 10.10.10.201

Host compute02
    Hostname 10.10.10.202

Host compute03
    Hostname 10.10.10.203

Host network01
    Hostname 10.10.10.111

Host network02
    Hostname 10.10.10.112

Host compute03
    Hostname 10.10.10.113

Host storage01
    Hostname 10.10.10.151

Host storage02
    Hostname 10.10.10.152

Host storage03
    Hostname 10.10.10.153
EOF

cat << EOF > inventory
[control]
control[01:03]

[network]
network[01:03]

[compute]
compute[01:03]

[storage]
storage[01:03]

[haproxy:children]
network

[mariadb:children]
control

[rabbitmq:children]
control

[keystone:children]
control

[glance:children]
control

[nova:children]
control

[neutron:children]
network

[memcached:children]
control

[horizon:children]
control

[heat:children]
control

[glance-api:children]
glance

[glance-registry:children]
glance

[nova-api:children]
nova

[nova-conductor:children]
nova

[nova-consoleauth:children]
nova

[nova-novncproxy:children]
nova

[nova-scheduler:children]
nova

[neutron-server:children]
control

[neutron-agents:children]
neutron

[heat-api:children]
heat

[heat-api-cfn:children]
heat

[heat-engine:children]
heat
EOF

# Pipework is what we use to setup the docker networking. Apache2 License
wget https://raw.githubusercontent.com/jpetazzo/pipework/f0e1fe018570955571fd67a98f04f63158cd3ed9/pipework
chmod +x pipework

# This launches the "nodes" for the Kolla containers
for i in {01..03}; do
    setup_container control $i 10$i
done

for i in {01..03}; do
    setup_container compute $i 20$i
done

for i in {01..03}; do
    setup_container network $i 11$i
done

for i in {01..03}; do
    setup_container storage $i 15$i
done

# Add ip on mgmt bridge to ssh into container
ip a a 10.10.10.1/24 dev br_kolla_mgmt

clone_docker

# Actually do the deployment
tools/kolla-ansible deploy || print_failure

print_summary

# TODO(SamYaple): Actually do functional testing of OpenStack
