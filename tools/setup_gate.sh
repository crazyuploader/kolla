#!/bin/bash

ACTION=build
BASE_DISTRO=centos
INSTALL_TYPE=source2

tools/setup_gate2.sh
tox -e $ACTION-$BASE_DISTRO-$INSTALL_TYPE
