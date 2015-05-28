#!/bin/bash
#
# This script is used to setup Kolla develop environment,
# after running this script, you can run Kolla functional test.
# NOTE: This script was only tested on redhat/debian/suse platform families.
#

set -xu

DOCKER_MIN_VERSION=1.6.0
COMPOSE_MIN_VERSION=1.3.0

function check_prerequisites() {
    local flag=0

    if [[ $EUID -ne 0 ]]; then
        echo You must execute this script as root.
        flag=1
    fi

    if [ "$OSTYPE" != "linux-gnu" ]; then
        echo Platform not supported.
        flag=1
    fi

    if [ "$HOSTTYPE" != "x86_64" ]; then
        echo Machine type not supported.
        flag=1
    fi

    if ! type pip &>/dev/null; then
        echo You should install pip before running this script.
        echo Use one of the below commands to install:
        echo yum install python-pip
        echo apt-get install python-pip
        flag=1
    fi

    [ $flag -ne 0 ] && exit 1
}

function check_docker_version() {
    local docker_version
    local result
    if type docker &>/dev/null; then
        docker_version=$(docker --version 2>/dev/null | awk -F"[ ,]" '{print $3}')
        result=$(awk 'BEGIN{print '$docker_version' >= '$DOCKER_MIN_VERSION'}')
        if [ $result = 1 ]; then
            return 0
        fi
    fi
    return 1
}

function check_compose_version() {
    local compose_version
    local result
    if which docker-compose &>/dev/null; then
        compose_version=$(docker-compose --version 2>/dev/null | awk '{print $NF}')
        result=$(awk 'BEGIN{print '$compose_version' >= '$COMPOSE_MIN_VERSION'}')
        if [ $result = 1 ]; then
            return 0
        fi
    fi
    return 1
}

function start_docker() {
    pkill -x -9 docker
    if check_docker_version; then
        docker -d &>/dev/null &
    else
        curl -sSL https://get.docker.com/builds/Linux/x86_64/docker-$DOCKER_MIN_VERSION -o /usr/local/bin/docker
        chmod +x /usr/local/bin/docker
        /usr/local/bin/docker -d &>/dev/null &
    fi
}

function create_group() {
    getent group docker
    result=$?
    if [ $result -eq 0 ]; then # 0: key already exists, nothing to do
        return
    elif [ $result -eq 2 ]; then # 2: key could not be found in database
        groupadd docker
        chown root:docker /var/run/docker.sock
        usermod -a -G docker ${SUDO_USER:-$USER}
    else
        echo Unexpected failure: $result
        exit
    fi
}

function install_compose() {
    pip install docker-compose
    if ! check_compose_version; then
        pip install -e git://github.com/docker/compose#egg=docker-compose
    fi
}

function install_openstack_clients() {
    pip install python-keystoneclient python-glanceclient python-cinderclient \
                python-neutronclient python-novaclient python-heatclient
}

# Check for root privileges and correct platform
check_prerequisites

# Start Docker service
start_docker

# Ensure executing user is placed in the docker group
create_group

# Ensure docker-compose is the supported version
install_compose

# Install OpenStack service clients
install_openstack_clients
