#!/bin/bash

set -o xtrace

export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

sudo tests/gate_probe.sh


exit 1
