#!/bin/bash
#
# This script is used to setup Kolla development environment,
# after running this script, you can run Kolla functional test.
# NOTE: This script was only tested on redhat/debian/suse platform families.
#

set -x

DOCKER_MIN_VERSION=1.6.0
COMPOSE_MIN_VERSION=1.3.0
BASE_DIR=/tmp

function check_docker_version() {
    local docker_version
    local result
    if which docker &>/dev/null; then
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
    if check_docker_version; then
        systemctl start docker
    else
        curl -sSL https://get.docker.com/builds/Linux/x86_64/docker-$DOCKER_MIN_VERSION -o /usr/bin/docker
        chmod +x /usr/bin/docker
        kill -9 $(pidof docker) || true
        /usr/bin/docker -d &>/dev/null &
    fi
}

function install_compose() {
    if ! check_compose_version; then
        mkdir -p $BASE_DIR
        rm -rf $BASE_DIR/compose
        git clone https://github.com/docker/compose $BASE_DIR/compose
        pip install -e $BASE_DIR/compose
    fi
}

function install_dependency() {
    pip install python-keystoneclient python-glanceclient python-cinderclient \
                python-neutronclient python-novaclient python-heatclient
}

## Start Docker service
start_docker

## Install Docker Compose
install_compose

## Install Dependency
install_dependency
