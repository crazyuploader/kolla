#!/bin/bash

set -o xtrace
set -o errexit

export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

function check_failure {
    docker ps -a
    failed_containers=$(docker ps -a --format "{{.Names}}" --filter status=exited)

    for failed in ${failed_containers}; do
        docker logs --tail all ${failed}
    done

    if [[ -n ${failed_containers} ]]; then
        echo 'FAILED'
        exit 1
    fi
}

function collect_logs {
    if [[ -f /var/log/upstart/docker.log ]]; then
        cp /var/log/upstart/docker.log /tmp/logs/docker.log
    else
        journalctl -u docker >> /tmp/logs/docker.log
    fi

    #DEBUG
    set +o errexit
    cat /var/log/upstart/docker.log
    journalctl -u docker
    docker run -it -d ubuntu sleep infinity
    docker ps -a
    docker info
    pip freeze
    mount
    exit 1
}

# Populate globals.yml
cat << EOF > /etc/kolla/globals.yml
---
kolla_base_distro: "$1"
kolla_install_type: "$2"
kolla_internal_address: "169.254.169.10"
docker_restart_policy: "never"
network_interface: "eth0"
neutron_external_interface: "fake_interface"
EOF

# Create dummy interface for neutron
ip l a fake_interface type dummy

# Actually do the deployment
tools/kolla-ansible deploy || collect_logs

check_failure

# TODO(SamYaple): Actually do functional testing of OpenStack
