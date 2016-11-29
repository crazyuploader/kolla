#!/bin/bash

set -o xtrace

function pack_registry {
    set +o errexit
    mkdir $WORKSPACE/images
    ls /tmp/kolla_registry
    tar -zcvf $WORKSPACE/images/kolla_registry.tar.gz /tmp/kolla_registry
    ls $WORKSPACE/images
    set -o errexit
}

(pack_registry 2>&1) > /tmp/logs/pack_info_$(date +%s)
