#!/bin/bash

set -o errexit

CMD="/usr/bin/ceph-mon"
ARGS="-d -i ${MON_NAME}"

# Loading common functions.
source /opt/kolla/kolla-common.sh

# Execute config strategy
set_configs

if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    # Import the client.admin keyring and the monitor keyring into a new, temporary one
    ceph-authtool /tmp/ceph.mon.keyring --create-keyring --import-keyring /etc/ceph/ceph.client.admin.keyring
    ceph-authtool /tmp/ceph.mon.keyring --import-keyring /etc/ceph/ceph.mon.keyring
    # Make the monitor dir
    mkdir -p /var/lib/ceph/mon/ceph-${MON_NAME}
    # Prepare the monitor with the map and keyring
    ceph-mon --mkfs -i ${MON_NAME} --monmap /etc/ceph/monmap --keyring /tmp/ceph.mon.keyring
    # Clean up temp key
    rm /tmp/ceph.mon.keyring
    exit 0
fi

exec $CMD $ARGS
