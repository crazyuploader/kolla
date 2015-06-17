#!/bin/bash

set -o errexit

CMD="/usr/bin/keystone-all"

# Run Kolla common script
echo "Running the kolla-common script"
source /opt/kolla/kolla-common.sh

set_configs

exec $CMD
