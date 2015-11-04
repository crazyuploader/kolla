#!/bin/bash

set -o xtrace
set -o errexit

export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
export LOGS="/root/logs"


function setup_sysctl {
    sysctl -w net.ipv4.ip_nonlocal_bind=1
    sysctl -w net.ipv4.ip_forward=1
    sysctl -w net.ipv4.conf.all.rp_filter=0
    sysctl -w net.ipv4.conf.default.rp_filter=0
}

function print_summary {
    # TODO(SamYaple): Actually validate that all containers are started
    for group in compute control network storage; do
        for i in {1..3}; do
            echo ===============
            docker exec -i kolla_${group}${i} docker ps -a
            docker exec -i kolla_${group}${i} ip a
            echo ++++++++++++++++++++++++${group}${i}++++++++++++++++++++++++++
            docker exec -i kolla_${group}${i} docker ps -a --no-trunc -q | xargs -n1 -r docker exec -i kolla_${group}${i} docker logs
            docker exec -i kolla_${group}${i} docker ps -a --no-trunc -q | xargs -n1 -r docker exec -i kolla_${group}${i} docker inspect
            echo ++++++++++++++++++++++++${group}${i}++++++++++++++++++++++++++
            echo
        done
    done
    cat /proc/meminfo
    ps -eo pmem,pcpu,vsize,pid,cmd | sort -k 1 -nr | head -50
}

function print_network {
    ip a
    brctl show
}

function clone_docker {
    # This function produces a lot of output, enough to actually slow down the
    # gate logging to stdout. We turn off command echoing here to prevent that.
    set +o xtrace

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
    set -o xtrace
}

function setup_container {
    local group
    local num
    local ip

    group=$1
    num=$2
    ip=$3

    docker run -d -t --net=none --privileged -e SSH_PUB="$(cat ~/.ssh/id_rsa.pub)" --name kolla_${group}${num} -v /lib/modules:/lib/modules:ro kollaglue/ubuntu-source-dind
    ./pipework br_kolla_mgmt -i mgmt -l ${group}${num}_mgmt kolla_${group}${num} 10.10.10.${ip}/24
    # We must set an IP with pipework, but we don't use it
    ./pipework br_kolla_neut -i neut -l ${group}${num}_neut kolla_${group}${num} 169.254.0.0/32
}

function print_failure {
    print_network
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
network_interface: "mgmt"
neutron_external_interface: "neut"
set_sysctl: "no"
enable_heat: "no"
enable_horizon: "no"
EOF

# Setup ssh config
cat << EOF > ~/.ssh/config
Host *
    StrictHostKeyChecking no
    UserKnownHostsFile=/dev/null

Host control1
    Hostname 10.10.10.101

Host control2
    Hostname 10.10.10.102

Host control3
    Hostname 10.10.10.103

Host compute1
    Hostname 10.10.10.201

Host compute2
    Hostname 10.10.10.202

Host compute3
    Hostname 10.10.10.203

Host network1
    Hostname 10.10.10.111

Host network2
    Hostname 10.10.10.112

Host network3
    Hostname 10.10.10.113

Host storage1
    Hostname 10.10.10.151

Host storage2
    Hostname 10.10.10.152

Host storage3
    Hostname 10.10.10.153
EOF

cat << EOF > inventory
[control]
control[1:3]

[network]
network[1:3]

[compute]
compute[1:3]

[storage]
storage[1:3]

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
for i in {1..3}; do
    setup_container control $i 10$i
done

for i in {1..3}; do
    setup_container compute $i 20$i
done

for i in {1..3}; do
    setup_container network $i 11$i
done

for i in {1..3}; do
    setup_container storage $i 15$i
done

# Add ip on mgmt bridge to ssh into container
ip a a 10.10.10.1/24 dev br_kolla_mgmt

# This produces alot of output that is rarely if ever useful
echo Starting btrfs subvolumes clone
clone_docker 2>&1 > ${LOGS}/btrfs_clone.log
echo Completed btrfs subvolumes clone

# We can't set sysctl stuff from inside a container, so we set them now
setup_sysctl

# Actually do the deployment
tools/kolla-ansible -i ./inventory deploy || print_failure

print_summary

# TODO(SamYaple): Actually do functional testing of OpenStack
