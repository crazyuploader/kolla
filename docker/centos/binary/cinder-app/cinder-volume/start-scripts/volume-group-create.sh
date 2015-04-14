#!/bin/bash

set -e

backing_file=/opt/data/cinder_volume

check_required_vars LVM_LO_VOLUME_SIZE VOLUME_GROUP

# Set up the volume group.
if ! vgs ${VOLUME_GROUP}; then
    # Create a backing file to hold our volumes.
    [[ -f $backing_file ]] || truncate -s ${LVM_LO_VOLUMES_SIZE} $backing_file
    vg_dev=`losetup -f --show $backing_file`
    # Only create volume group if it doesn't already exist
    if ! vgs ${VOLUME_GROUP}; then
        vgcreate ${VOLUME_GROUP} $vg_dev
    fi
fi

# Remove iscsi targets
cinder-rtstool get-targets | xargs -rn 1 cinder-rtstool delete

