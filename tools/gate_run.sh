#!/bin/bash

function pack_registry {
    sudo mkdir "images"
    FILENAME=${BUILD_BASE}-${BUILD_TYPE}-${ZUUL_BRANCH}-registry.tar.gz
    sudo tar -zcf "images/$FILENAME" -C /tmp/kolla_registry .
    sudo chmod 755 -R images
}

tools/setup_gate.sh
tox -e $ACTION-$BASE_DISTRO-$INSTALL_TYPE

if [[ -n $PACK_REGISTRY ]] && [[ $ACTION == "build" ]]; then
    pack_registry
fi
