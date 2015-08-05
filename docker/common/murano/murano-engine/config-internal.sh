#!/bin/bash

set -e

CMD="/usr/bin/murano-engine"
ARGS="--config-file /etc/murano/murano.conf"

. /opt/kolla/kolla-common.sh
. /opt/kolla/config-murano.sh

exec $CMD $ARGS
