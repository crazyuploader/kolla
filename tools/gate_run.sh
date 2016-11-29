#!/bin/bash

tools/setup_gate.sh
tox -e $ACTION-$BASE_DISTRO-$INSTALL_TYPE

if [[ -n $PACK_REGISTRY ]] && [[ $ACTION == "build" ]]; then
    tools/pack_registry.sh $BASE_DISTRO $INSTALL_TYPE
fi
