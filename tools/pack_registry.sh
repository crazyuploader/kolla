#!/bin/bash

set -o xtrace

export BUILD_BASE=$1
export BUILD_TYPE=$2

function pack_registry {
    set +o errexit
    env
    sudo mkdir $WORKSPACE/images
    ls /tmp/kolla_registry
    sudo tar -zcvf "$WORKSPACE/images/${BUILD_BASE}-${BUILD_TYPE}-registry.tar.gz" /tmp/kolla_registry
    sudo ls "$WORKSPACE/images"
    sudo mv "$WORKSPACE/images/*.tar.gz" /tmp/logs/
    set -o errexit
}

(pack_registry 2>&1) > /tmp/logs/pack_info_$(date +%s)
