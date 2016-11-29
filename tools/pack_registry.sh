#!/bin/bash

set -o xtrace

export BUILD_BASE=$1
export BUILD_TYPE=$2

function pack_registry {
    set +o errexit
    env
    sudo mkdir "images"
    ls /tmp/kolla_registry
    FILENAME=${BUILD_BASE}-${BUILD_TYPE}-registry.tar.gz
    sudo tar -zcvf "images/$FILENAME" -C /tmp/kolla_registry .
    sudo ls -alh /tmp/kolla_registry/
    sudo ls -alh "images"
    sudo cp images/$FILENAME /tmp/logs/$FILENAME
    sudo chmod 755 -R images
    set -o errexit
}

pack_registry
