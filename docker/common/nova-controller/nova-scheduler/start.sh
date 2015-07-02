#!/bin/bash
set -o errexit

CMD="/usr/bin/nova-scheduler"
ARGS="--config-file /etc/nova/nova.conf"

# Loading common functions.
source /opt/kolla/kolla-common.sh

# Config-internal script exec out of this function, it does not return here.
set_configs

exec $CMD $ARGS
