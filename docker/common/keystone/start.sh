#!/bin/bash

set -o errexit

CMD="/usr/bin/keystone-all"

# Run Kolla common script
echo "Running the kolla-common script"
source /opt/kolla/kolla-common.sh

set_configs

# Bootstrap and exit if BOOTSTRAP variable is set
if [[ "${!BOOTSTRAP[@]}" ]]; then
    su -c "keystone-manage db_sync" keystone
    exit 0
fi

exec $CMD
