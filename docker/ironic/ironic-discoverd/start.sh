#!/bin/bash
set -o errexit

CMD="/usr/bin/ironic-discoverd"
ARGS="--config-file /etc/ironic-discoverd/discoverd.conf"

source /opt/kolla/kolla-common.sh
set_configs

exec $CMD $ARGS
