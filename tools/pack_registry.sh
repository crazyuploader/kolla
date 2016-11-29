#!/bin/bash

set -o xtrace

function pack_registry {
    set +o errexit
    env
    sudo mkdir $WORKSPACE/images
    ls /tmp/kolla_registry
    sudo tar -zcvf $WORKSPACE/images/$1-$2-registry.tar.gz /tmp/kolla_registry
    sudo ls $WORKSPACE/images
    set -o errexit
}

(pack_registry 2>&1) > /tmp/logs/pack_info_$(date +%s)
