#!/bin/bash

set -o xtrace

export BUILD_BASE=$1
export BUILD_TYPE=$2

function pack_registry {
    set +o errexit
    env
    sudo mkdir "$WORKSPACE/images"
    ls /tmp/kolla_registry
    FILENAME=${BUILD_BASE}-${BUILD_TYPE}-registry.tar.gz
    sudo tar -zcvf "$WORKSPACE/images/$FILENAME" -C /tmp/kolla_registry .
    sudo ls -alh /tmp/kolla_registry/
    sudo ls -alh "$WORKSPACE/images"
    sudo cp v$WORKSPACE/images/$FILENAME /tmp/logs/$FILENAME
    set -o errexit
}

pack_registry
