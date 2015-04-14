#!/bin/bash

set -e

backing_file=/opt/data/cinder_volume

check_required_vars CINDER_LVM_LO_VOLUME_SIZE CINDER_VOLUME_GROUP

# Set up the volume group.
if ! vgs ${CINDER_VOLUME_GROUP}; then
    # Create a backing file to hold our volumes.
    [[ ! -f $backing_file ]] && truncate -s ${CINDER_LVM_LO_VOLUMES_SIZE} $backing_file
    vg_dev=`losetup -f --show $backing_file`
    # Only create volume group if it doesn't already exist
    if ! vgs ${CINDER_VOLUME_GROUP}; then
        vgcreate ${CINDER_VOLUME_GROUP} $vg_dev
    fi
fi

# Remove iscsi targets
cinder-rtstool get-targets | xargs -rn 1 cinder-rtstool delete

