#!/bin/bash

set -o xtrace

pack_registry {
    set +o errexit
    ls /tmp/kolla_registry
    tar -zcvf ~/images/kolla_registry.tar.gz /tmp/kolla_registry
    ls ~/images
    pwd
}

(pack_registry 2>&1) > /tmp/logs/pack_info_$(date +%s)
