#!/bin/bash
set -o errexit

CMD="/usr/bin/ceph-osd"
ARGS="-f -d -i ${OSD_ID}"

# Loading common functions.
source /opt/kolla/kolla-common.sh

# Execute config strategy
set_configs

if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    # Add OSD key to the authentication database
    if [ ! -e /etc/ceph/ceph.client.admin.keyring ]; then
        echo "Cannot authenticate to Ceph monitor without /etc/ceph/ceph.client.admin.keyring. Retrieve this from /etc/ceph on a monitor node."
        exit 1
    fi

    ceph auth get-or-create osd.${OSD_ID} osd 'allow *' mon 'allow profile osd' -o /var/lib/ceph/osd/ceph-${OSD_ID}/keyring

    ceph osd crush add ${OSD_ID} ${WEIGHT} root=default
    exit 0
fi

exec $CMD $ARGS
