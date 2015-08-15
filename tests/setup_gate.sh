#!/bin/bash

set -o xtrace
set -o errexit

uname -a

if [[ $(hostname | grep hpcloud) ]]; then
    export DEV="vdb"
elif [[ $(hostname | grep rax) ]]; then
    export DEV="xvde"
else
    echo "I do not recognize this gate machine"
    exit 1
fi

distro=$(awk -F'[="]'+ '/^ID/ {print tolower($2); exit}' /etc/*-release)
exec tests/setup_${distro}.sh
