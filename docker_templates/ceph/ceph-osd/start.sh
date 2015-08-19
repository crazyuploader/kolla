#!/bin/bash
set -o errexit

CMD="/usr/bin/ceph-osd"
ARGS="-f -d -i ${OSD_ID} --osd-journal ${OSD_J} -k /var/lib/ceph/osd/ceph-${OSD_ID}/keyring"

# Loading common functions.
source /opt/kolla/kolla-common.sh

# Execute config strategy
set_configs

if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    ceph-osd -i $OSD_ID --mkfs --mkjournal --osd-journal ${OSD_J}
    # Add OSD key to the authentication database
    if [ ! -e /etc/ceph/${CLUSTER}.client.admin.keyring ]; then
        echo "Cannot authenticate to Ceph monitor without /etc/ceph/${CLUSTER}.client.admin.keyring. Retrieve this from /etc/ceph on a monitor node."
        exit 1
    fi

    ceph auth get-or-create osd.${OSD_ID} osd 'allow *' mon 'allow profile osd' -o /var/lib/ceph/osd/${CLUSTER}-${OSD_ID}/keyring

    # Add the OSD to the CRUSH map
    if [ ! -n "${HOSTNAME}" ]; then
        echo "HOSTNAME not set; cannot add OSD to CRUSH map"
        exit 1
    fi

    ceph osd crush add ${OSD_ID} ${WEIGHT} root=default host=${HOSTNAME}
    exit 0
fi

exec $CMD $ARGS
