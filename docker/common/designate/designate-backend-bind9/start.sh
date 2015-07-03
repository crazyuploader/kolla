#!/bin/bash

set -o errexit
CMD="/usr/sbin/named -u named -g"
ARGS=""

# Loading common functions.
source /opt/kolla/kolla-common.sh

# Config-internal script exec out of this function, it does not return here.
set_configs

exec $CMD $ARGS
