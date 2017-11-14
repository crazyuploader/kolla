#!/bin/bash

set -o errexit
set -o xtrace

tools/setup_gate.sh
tox -e $ACTION-$BASE_DISTRO-$INSTALL_TYPE
