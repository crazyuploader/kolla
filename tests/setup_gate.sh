#!/bin/bash

set -o xtrace
set -o errexit

if [[ $(hostname | grep hpcloud) ]]; then
    export DEV="vdb"
elif [[ $(hostname | grep rax) ]]; then
    export DEV="xvde"
fi

distro=$(awk -F'[="]'+ '/^ID/ {print tolower($2); exit}' /etc/*-release)
exec tests/setup_${distro}.sh
