#!/bin/bash

DOCKER_MIN_VERSION=1.6.0
COMPOSE_MIN_VERSION=1.3.0
BASE_DIR=/tmp
PROJECT_DIR=$(cd $(dirname $0)/.. && pwd)
GLOBAL_FLAG=0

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
        mkdir -p $BASE_DIR
        curl -sSL https://get.docker.com/builds/Linux/x86_64/docker-$DOCKER_MIN_VERSION -o $BASE_DIR/docker
        chmod +x $BASE_DIR/docker
        killall -9 docker || true
        $BASE_DIR/docker -d &>/dev/null &
    fi
}

function install_compose() {
    if ! check_compose_version; then
        git clone https://github.com/docker/compose $BASE_DIR/compose
        pip install -e $BASE_DIR/compose
    fi
}

function install_dependency() {
    pip install python-keystoneclient python-glanceclient python-cinderclient \
                python-neutronclient python-novaclient python-heatclient
}

function build_docker_images() {
    # $PROJECT_DIR/tools/build-all-docker-images --release
    echo Build Docker images
}

function deploy_openstack() {
    # $PROJECT_DIR/tools/genenv
    # $PROJECT_DIR/tools/kolla start
    echo Deploy OpenStack environment
}

function check_openstack_services() {
    echo Check OpenStack services
}

function check_create_vm() {
    echo Check create OpenStack VM instance
}

## Start Docker service
start_docker

## Install Docker Compose
install_compose

## Install Dependency
install_dependency

## Build Docker images
build_docker_images

## Deploy OpenStack Environment
deploy_openstack

## Check OpenStack Services
check_openstack_services

## Check Create VM instance
check_create_vm

if [ $GLOBAL_FLAG != 0 ]; then
    exit $GLOBAL_FLAG
else
    exit 0
fi
