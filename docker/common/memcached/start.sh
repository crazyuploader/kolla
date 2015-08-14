#!/bin/bash

set -o errexit

# Loading common functions.
source /opt/kolla/kolla-common.sh

# Execute config strategy
set_configs

source /etc/sysconfig/memcached

CMD="/usr/bin/memcached"
ARGS="-u memcached -vv $OPTIONS"

exec $CMD $ARGS
