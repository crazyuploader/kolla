#!/bin/bash

set -o errexit

CMD="/usr/bin/cinder-scheduler"
ARGS=""

# Config-internal script exec out of this function, it does not return here.
set_configs
# Loading common functions.
source /opt/kolla/kolla-common.sh

exec $CMD $ARGS
