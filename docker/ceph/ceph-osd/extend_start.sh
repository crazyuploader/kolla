#!/bin/bash

if [[ ! -d "/var/log/kolla/ceph" ]]; then
    mkdir -p /var/log/kolla/ceph
fi
if [[ $(stat -c %a /var/log/kolla/ceph) != "755" ]]; then
    chmod 755 /var/log/kolla/ceph
fi

running_cmd(){
    eval $1
    if [[ $? -ne 0 ]]; then
        echo "Command failed $1"
        exit 1
    fi
}

partprobe_device() {
    local DEVICE=$1
    /usr/bin/udevadm settle --timeout=600
    /usr/bin/flock -s ${DEVICE} /usr/sbin/partprobe ${DEVICE}
    /usr/bin/udevadm settle --timeout=600
}

osd_get_bootstrap_keyring() {
    BOOTSTRAP_OSD_KEY=/var/lib/ceph/bootstrap-osd/ceph.keyring
    running_cmd "ceph auth get-or-create client.bootstrap-osd mon \"allow profile bootstrap-osd\" -o ${BOOTSTRAP_OSD_KEY}"
}

osd_generate_id() {
    local OSD_DATA_PARTITION_UUID=$1

    OSD_ID=`ceph --cluster ceph --name client.bootstrap-osd --keyring ${BOOTSTRAP_OSD_KEY} osd new ${OSD_DATA_PARTITION_UUID}`
    OSD_DIR="/var/lib/ceph/osd/ceph-${OSD_ID}"
    running_cmd "mkdir -p ${OSD_DIR}"
}

osd_add_keyring() {
    OSD_KEYRING=`ceph-authtool --gen-print-key`
    running_cmd "ceph-authtool ${OSD_DIR}/keyring --create-keyring --name osd.${OSD_ID} --add-key ${OSD_KEYRING}"
}

osd_initialize() {
    local OSD_DATA_PARTITION_UUID=$1
    running_cmd "ceph --cluster ceph --name client.bootstrap-osd --keyring ${BOOTSTRAP_OSD_KEY} mon getmap -o ${OSD_DIR}/activate.monmap"

    if [[ "${STORE_TYPE}" == "bluestore" ]]; then
        running_cmd "ceph-osd -d --cluster ceph --mkfs -i ${OSD_ID} --monmap ${OSD_DIR}/activate.monmap --osd-data ${OSD_DIR} --osd-uuid ${OSD_DATA_PARTITION_UUID}"
    else
        running_cmd "ceph-osd --cluster ceph --mkfs -i ${OSD_ID} --monmap ${OSD_DIR}/activate.monmap --osd-data ${OSD_DIR} --osd-journal ${OSD_DIR}/journal --osd-uuid ${OSD_DATA_PARTITION_UUID}"
    fi
    running_cmd "ceph auth add osd.${OSD_ID} osd \"allow *\" mon \"allow profile osd\" mgr \"allow profile osd\" -i ${OSD_DIR}/keyring"
}

format_partition() {
    local PARTITION=$1
    if [[ "${OSD_FILESYSTEM}" == "btrfs" ]]; then
        running_cmd "mkfs.btrfs -f ${PARTITION}"
    elif [[ "${OSD_FILESYSTEM}" == "ext4" ]]; then
        running_cmd "mkfs.ext4 ${PARTITION}"
    else
        running_cmd "mkfs.xfs -f ${PARTITION}"
    fi
}

reset_osd_weight() {
    local PARTITION=$1
    if [[ "${!CEPH_CACHE[@]}" ]]; then
        CEPH_ROOT_NAME=cache
    fi

    if [[ "${OSD_INITIAL_WEIGHT}" == "auto" ]]; then
        OSD_INITIAL_WEIGHT=$(parted --script ${PARTITION} unit TB print | awk 'match($0, /^Disk.* (.*)TB/, a){printf("%.2f", a[1])}')
    fi

    # These commands only need to be run once per host but are safe to run
    # repeatedly. This can be improved later or if any problems arise.
    running_cmd "ceph osd crush add-bucket ${HOSTNAME}${CEPH_ROOT_NAME:+-${CEPH_ROOT_NAME}} host"
    running_cmd "ceph osd crush move ${HOSTNAME}${CEPH_ROOT_NAME:+-${CEPH_ROOT_NAME}} root=${CEPH_ROOT_NAME:-default}"
    # Adding osd to crush map
    running_cmd "ceph osd crush add ${OSD_ID} ${OSD_INITIAL_WEIGHT} host=${HOSTNAME}${CEPH_ROOT_NAME:+-${CEPH_ROOT_NAME}}"
}

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    # NOTE(SamYaple): Static gpt partcodes
    CEPH_JOURNAL_TYPE_CODE="45b0969e-9b03-4f30-b4c6-b4b80ceff106"
    CEPH_OSD_TYPE_CODE="4fbd7e29-9d25-41b8-afd0-062c0ceff05d"

    # Wait for ceph quorum before proceeding
    running_cmd "ceph quorum_status"

    if [[ "${STORE_TYPE}" == "bluestore" ]]; then
        CEPH_BLOCK_TYPE_CODE="cafecafe-9b03-4f30-b4c6-b4b80ceff106"
        CEPH_BLOCK_DB_TYPE_CODE="30cd0809-c2b2-499c-8879-2d6b78529876"
        CEPH_BLOCK_WAL_TYPE_CODE="5ce17fce-4087-4169-b7ff-056cc58472be"

        # Generate partition uuid
        OSD_PARTITION_UUID=`uuidgen`
        BLOCK_PARTITION_UUID=`uuidgen`

        # Formatting disk for ceph bluestore
        running_cmd "sgdisk --zap-all -- ${OSD_DEV}"
        running_cmd "sgdisk --new=1:0:+100M --partition-guid=1:${OSD_PARTITION_UUID} --mbrtogpt -- ${OSD_DEV}"
        partprobe_device "${OSD_DEV}"
        running_cmd "sgdisk --largest-new=2 --partition-guid=2:${BLOCK_PARTITION_UUID} --mbrtogpt -- ${OSD_DEV}"
        partprobe_device "${OSD_DEV}"

        # Destroy existing partition table and content for disk
        # In order to clear the bluestore data of old cluster,
        # initialization may fail if there is no such step.
        wipefs --all ${OSD_PARTITION}
        dd if=/dev/zero of=${OSD_PARTITION} bs=1M count=100
        wipefs --all ${BLOCK_PARTITION}
        dd if=/dev/zero of=${BLOCK_PARTITION} bs=1M count=100
        sgdisk --zap-all -- "${OSD_DEV}"
        sgdisk --clear --mbrtogpt -- "${OSD_DEV}"
        partprobe_device "${OSD_DEV}"

        # Formatting disk for ceph bluestore
        running_cmd "sgdisk --new=1:0:+100M --partition-guid=1:${OSD_PARTITION_UUID} --mbrtogpt -- ${OSD_DEV}"
        partprobe_device "${OSD_DEV}"
        running_cmd "sgdisk --largest-new=2 --partition-guid=2:${BLOCK_PARTITION_UUID} --mbrtogpt -- ${OSD_DEV}"
        partprobe_device "${OSD_DEV}"

        # Get the ceph.bootstrap-osd.keyring
        osd_get_bootstrap_keyring

        # Generate osd id and mkdir osd directory
        osd_generate_id "${OSD_PARTITION_UUID}"

        # Format the disk
        format_partition ${OSD_PARTITION}

        running_cmd "mount ${OSD_PARTITION} ${OSD_DIR}"

        running_cmd "ln -s /dev/disk/by-partuuid/${BLOCK_PARTITION_UUID} ${OSD_DIR}/block"

        if [[ -n "${BLOCK_DB_PARTITION_UUID}" ]]; then
            running_cmd "ln -s /dev/disk/by-partuuid/${BLOCK_DB_PARTITION_UUID} ${OSD_DIR}/block.db"
            echo "${BLOCK_DB_PARTITION_UUID}" > "${OSD_DIR}/block.db_uuid"
        fi

        if [[ -n "${BLOCK_WAL_PARTITION_UUID}" ]]; then
            running_cmd "ln -s /dev/disk/by-partuuid/${BLOCK_WAL_PARTITION_UUID} ${OSD_DIR}/block.wal"
            echo "${BLOCK_WAL_PARTITION_UUID}" > "${OSD_DIR}/block.wal_uuid"
        fi

        # Add osd keyring to ceph auth
        osd_add_keyring

        # Write osd parameters to the osd data folder
        echo "bluestore" > "${OSD_DIR}/type"
        echo "${OSD_PARTITION_UUID}" > "${OSD_DIR}/fsid"
        echo "${BLOCK_PARTITION_UUID}" > "${OSD_DIR}/block_uuid"

        # Initialize osd
        osd_initialize "${OSD_PARTITION_UUID}"

        running_cmd "umount ${OSD_PARTITION}"

        reset_osd_weight ${OSD_DEV}

        running_cmd "sgdisk --change-name=1:KOLLA_CEPH_DATA_BS_${OSD_ID} --typecode=1:${CEPH_OSD_TYPE_CODE} -- ${OSD_DEV}"
        partprobe_device "${OSD_DEV}"

        running_cmd "sgdisk --change-name=2:KOLLA_CEPH_DATA_BS_${OSD_ID}_B --typecode=2:${CEPH_BLOCK_TYPE_CODE} -- ${OSD_DEV}"
        partprobe_device "${OSD_DEV}"

        if [[ -n "${BLOCK_DB_PARTITION_NUM}" ]]; then
            running_cmd "sgdisk --change-name=${BLOCK_DB_PARTITION_NUM}:KOLLA_CEPH_DATA_BS_${OSD_ID}_D --typecode=${BLOCK_DB_PARTITION_NUM}:${CEPH_BLOCK_DB_TYPE_CODE} -- ${BLOCK_DB_DEV}"
            partprobe_device "${BLOCK_DB_DEV}"
        fi

        if [[ -n "${BLOCK_WAL_PARTITION_NUM}" ]]; then
            running_cmd "sgdisk --change-name=${BLOCK_WAL_PARTITION_NUM}:KOLLA_CEPH_DATA_BS_${OSD_ID}_W --typecode=${BLOCK_WAL_PARTITION_NUM}:${CEPH_BLOCK_WAL_TYPE_CODE} -- ${BLOCK_WAL_DEV}"
            partprobe_device "${BLOCK_WAL_DEV}"
        fi
    else
        # Default is filestore
        if [[ "${USE_EXTERNAL_JOURNAL}" == "False" ]]; then
            # Generate uuid
            OSD_PARTITION_UUID=`uuidgen`
            JOURNAL_PARTITION_UUID=`uuidgen`

            # Formatting disk for ceph
            sgdisk --zap-all -- "${OSD_DEV}"
            running_cmd "sgdisk --new=2:0:+5120M --partition-guid=2:${JOURNAL_PARTITION_UUID} --mbrtogpt -- ${JOURNAL_DEV}"
            partprobe_device "${JOURNAL_DEV}"
            running_cmd "sgdisk --largest-new=1 --partition-guid=1:${OSD_PARTITION_UUID} --mbrtogpt -- ${OSD_DEV}"
            partprobe_device "${OSD_DEV}"
        fi

        # Get the ceph.bootstrap-osd.keyring
        osd_get_bootstrap_keyring

        # Generate osd id and mkdir osd directory
        osd_generate_id "${OSD_PARTITION_UUID}"

        # Format the disk
        format_partition ${OSD_PARTITION}

        running_cmd "mount ${OSD_PARTITION} ${OSD_DIR}"

        running_cmd "ln -s /dev/disk/by-partuuid/${JOURNAL_PARTITION_UUID} ${OSD_DIR}/journal"

        # Add osd keyring to ceph auth
        osd_add_keyring

        # Initialize osd
        osd_initialize "${OSD_PARTITION_UUID}"

        running_cmd "umount ${OSD_PARTITION}"

        reset_osd_weight ${OSD_PARTITION}

        # Setting partition name based on ${OSD_ID}
        running_cmd "sgdisk --change-name=${OSD_PARTITION_NUM}:KOLLA_CEPH_DATA_${OSD_ID} --typecode=${OSD_PARTITION_NUM}:${CEPH_OSD_TYPE_CODE} -- ${OSD_DEV}"
        partprobe_device "${OSD_DEV}"
        running_cmd "sgdisk --change-name=${JOURNAL_PARTITION_NUM}:KOLLA_CEPH_DATA_${OSD_ID}_J --typecode=${JOURNAL_PARTITION_NUM}:${CEPH_JOURNAL_TYPE_CODE} -- ${JOURNAL_DEV}"
        partprobe_device "${JOURNAL_DEV}"
    fi
    exit 0
fi

if [[ -z "${JOURNAL_PARTITION}" ]]; then
    # Journal partition is empty, osd is bluestore
    ARGS="--id ${OSD_ID}"
else
    # Journal partition isn't empty, osd is filestore
    OSD_DIR="/var/lib/ceph/osd/ceph-${OSD_ID}"
    ARGS="-i ${OSD_ID} --osd-journal ${JOURNAL_PARTITION} -k ${OSD_DIR}/keyring"
fi
