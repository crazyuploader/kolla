#!/bin/bash

if [[ ! -d "/var/log/kolla/ceph" ]]; then
    mkdir -p /var/log/kolla/ceph
fi
if [[ $(stat -c %a /var/log/kolla/ceph) != "755" ]]; then
    chmod 755 /var/log/kolla/ceph
fi

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    # NOTE(SamYaple): Static gpt partcodes
    CEPH_JOURNAL_TYPE_CODE="45B0969E-9B03-4F30-B4C6-B4B80CEFF106"
    CEPH_OSD_TYPE_CODE="4FBD7E29-9D25-41B8-AFD0-062C0CEFF05D"
    CEPH_OSD_BS_BLOCK_TYPE_CODE="0FC63DAF-8483-4772-8E79-3D69D8477DE4"
    CEPH_OSD_BS_WAL_TYPE_CODE="5CE17FCE-4087-4169-B7FF-056CC58473F9"
    CEPH_OSD_BS_DB_TYPE_CODE="30CD0809-C2B2-499C-8879-2D6B78529876"

    # Wait for ceph quorum before proceeding
    ceph quorum_status

    if [[ "${OSD_STORETYPE}" == "bluestore" ]]; then
        if [[ "${USE_EXTERNAL_BLOCK}" == "False" ]]; then
            # Generate partition uuid
            OSD_BS_PARTUUID=$(uuidgen)
            OSD_BS_BLK_PARTUUID=$(uuidgen)
            sgdisk --zap-all -- "${OSD_BS_DEV}"
            sgdisk --new=1:0:+100M --partition-guid=1:"${OSD_BS_PARTUUID}" --mbrtogpt -- "${OSD_BS_DEV}"
            sgdisk --largest-new=2 --partition-guid=2:"${OSD_BS_BLK_PARTUUID}" --mbrtogpt -- "${OSD_BS_DEV}"
            partprobe || true
            sgdisk --zap-all -- "${OSD_BS_BLK_PARTITION}"
        else
            sgdisk --zap-all -- "${OSD_BS_PARTITION}"
            sgdisk --zap-all -- "${OSD_BS_BLK_PARTITION}"
        fi

        if [[ -n "${OSD_BS_WAL_DEV}" && -n "${OSD_BS_WAL_PARTITION}" ]]; then
            if [[ "${USE_EXTERNAL_BLOCK}" == "False" && "${OSD_BS_BLK_DEV}" != "${OSD_BS_WAL_DEV}" ]]; then
                sgdisk --zap-all -- "${OSD_BS_WAL_PARTITION}"
                CHECK_WAL_DEVICE="True"
            elif [[ "${USE_EXTERNAL_BLOCK}" == "True" ]]; then
                sgdisk --zap-all -- "${OSD_BS_WAL_PARTITION}"
                CHECK_WAL_DEVICE="True"
            fi
        fi

        if [[ -n "${OSD_BS_DB_DEV}" && -n "${OSD_BS_DB_PARTITION}" ]]; then
            if [[ "${USE_EXTERNAL_BLOCK}" == "False" && "${OSD_BS_BLK_DEV}" != "${OSD_BS_DB_DEV}" ]]; then
                sgdisk --zap-all -- "${OSD_BS_DB_PARTITION}"
                CHECK_DB_DEVICE="True"
            elif [[ "${USE_EXTERNAL_BLOCK}" == "True" ]]; then
                sgdisk --zap-all -- "${OSD_BS_DB_PARTITION}"
                CHECK_DB_DEVICE="True"
            fi
        fi

        partprobe || true

        OSD_ID=$(ceph osd new "${OSD_BS_PARTUUID}")
        OSD_DIR="/var/lib/ceph/osd/ceph-${OSD_ID}"
        mkdir -p "${OSD_DIR}"

        mkfs.xfs -f "${OSD_BS_PARTITION}"
        mount "${OSD_BS_PARTITION}" "${OSD_DIR}"

        OSD_KEYRING="$(ceph-authtool --gen-print-key)"
        ceph-authtool "${OSD_DIR}"/keyring --create-keyring --name "osd.${OSD_ID}" --add-key "${OSD_KEYRING}"

        echo "bluestore" > "${OSD_DIR}"/type

        ln -sf /dev/disk/by-partuuid/"${OSD_BS_BLK_PARTUUID}" "${OSD_DIR}"/block

        if [[ "${CHECK_WAL_DEVICE}" == "True" && -n "${OSD_BS_WAL_PARTUUID}" ]]; then
            ln -sf /dev/disk/by-partuuid/"${OSD_BS_WAL_PARTUUID}" "${OSD_DIR}"/block.wal
        fi

        if [[ "${CHECK_DB_DEVICE}" == "True" && -n "${OSD_BS_DB_PARTUUID}" ]]; then
            ln -sf /dev/disk/by-partuuid/"${OSD_BS_DB_PARTUUID}" "${OSD_DIR}"/block.db
        fi

        ceph-osd -i "${OSD_ID}" --mkfs --osd-data "${OSD_DIR}" --osd-uuid "${OSD_BS_PARTUUID}"
        ceph auth add "osd.${OSD_ID}" osd 'allow *' mon 'allow profile osd' -i "${OSD_DIR}/keyring"
        umount "${OSD_BS_PARTITION}"

        WEIGHT_PARTITION="${OSD_BS_BLK_PARTITION}"
    else
        if [[ "${USE_EXTERNAL_JOURNAL}" == "False" ]]; then
            # Formatting disk for ceph
            sgdisk --zap-all -- "${OSD_DEV}"
            sgdisk --new=2:1M:5G -- "${JOURNAL_DEV}"
            sgdisk --largest-new=1 -- "${OSD_DEV}"
            # NOTE(SamYaple): This command may throw errors that we can safely ignore
            partprobe || true
        fi

        OSD_ID=$(ceph osd create)
        OSD_DIR="/var/lib/ceph/osd/ceph-${OSD_ID}"
        mkdir -p "${OSD_DIR}"

        if [[ "${OSD_FILESYSTEM}" == "btrfs" ]]; then
            mkfs.btrfs -f "${OSD_PARTITION}"
        elif [[ "${OSD_FILESYSTEM}" == "ext4" ]]; then
            mkfs.ext4 "${OSD_PARTITION}"
        else
            mkfs.xfs -f "${OSD_PARTITION}"
        fi
        mount "${OSD_PARTITION}" "${OSD_DIR}"

        # This will through an error about no key existing. That is normal. It then
        # creates the key in the next step.
        ceph-osd -i "${OSD_ID}" --mkfs --osd-journal="${JOURNAL_PARTITION}" --mkkey
        ceph auth add "osd.${OSD_ID}" osd 'allow *' mon 'allow profile osd' -i "${OSD_DIR}/keyring"
        umount "${OSD_PARTITION}"

        WEIGHT_PARTITION=${OSD_PARTITION}
    fi

    if [[ "${!CEPH_CACHE[@]}" ]]; then
        CEPH_ROOT_NAME=cache
    fi

    if [[ "${OSD_INITIAL_WEIGHT}" == "auto" ]]; then
        # Because the block partition is a raw device, there is no disk label.
        # When this command is executed, an error is reported, so add "|| true" to ignore errors
        OSD_INITIAL_WEIGHT=$(parted --script ${WEIGHT_PARTITION} unit TB print | awk 'match($0, /^Disk.* (.*)TB/, a){printf("%.2f", a[1])}' || true )
    fi

    # These commands only need to be run once per host but are safe to run
    # repeatedly. This can be improved later or if any problems arise.
    ceph osd crush add-bucket "${HOSTNAME}${CEPH_ROOT_NAME:+-${CEPH_ROOT_NAME}}" host
    ceph osd crush move "${HOSTNAME}${CEPH_ROOT_NAME:+-${CEPH_ROOT_NAME}}" root=${CEPH_ROOT_NAME:-default}

    # Adding osd to crush map
    ceph osd crush add "${OSD_ID}" "${OSD_INITIAL_WEIGHT}" host="${HOSTNAME}${CEPH_ROOT_NAME:+-${CEPH_ROOT_NAME}}"

    # Setting partition name based on ${OSD_ID}
    if [[ "${OSD_STORETYPE}" == "bluestore" ]]; then
        sgdisk "--change-name=${OSD_BS_PARTNUM}:KOLLA_CEPH_DATA_BS_${OSD_ID}" "--typecode=${OSD_BS_PARTNUM}:${CEPH_OSD_TYPE_CODE}" -- "${OSD_BS_DEV}"
        sgdisk "--change-name=${OSD_BS_BLK_PARTNUM}:KOLLA_CEPH_DATA_BS_${OSD_ID}_B" "--typecode=${OSD_BS_BLK_PARTNUM}:${CEPH_OSD_BS_BLOCK_TYPE_CODE}" -- "${OSD_BS_BLK_DEV}"

        if [[ "${CHECK_WAL_DEVICE}" == "True" && -n "${OSD_BS_WAL_PARTNUM}" ]]; then
            sgdisk "--change-name=${OSD_BS_WAL_PARTNUM}:KOLLA_CEPH_DATA_BS_${OSD_ID}_W" "--typecode=${OSD_BS_WAL_PARTNUM}:${CEPH_OSD_BS_WAL_TYPE_CODE}" -- "${OSD_BS_WAL_DEV}"
        fi

        if [[ "${CHECK_DB_DEVICE}" == "True" && -n "${OSD_BS_DB_PARTNUM}" ]]; then
            sgdisk "--change-name=${OSD_BS_DB_PARTNUM}:KOLLA_CEPH_DATA_BS_${OSD_ID}_D" "--typecode=${OSD_BS_DB_PARTNUM}:${CEPH_OSD_BS_DB_TYPE_CODE}" -- "${OSD_BS_DB_DEV}"
        fi
    else
        sgdisk "--change-name=${OSD_PARTITION_NUM}:KOLLA_CEPH_DATA_${OSD_ID}" "--typecode=${OSD_PARTITION_NUM}:${CEPH_OSD_TYPE_CODE}" -- "${OSD_DEV}"
        sgdisk "--change-name=${JOURNAL_PARTITION_NUM}:KOLLA_CEPH_DATA_${OSD_ID}_J" "--typecode=${JOURNAL_PARTITION_NUM}:${CEPH_JOURNAL_TYPE_CODE}" -- "${JOURNAL_DEV}"
    fi
    partprobe || true

    exit 0
fi

OSD_DIR="/var/lib/ceph/osd/ceph-${OSD_ID}"
if [[ "${OSD_STORETYPE}" == "bluestore" ]]; then
    ARGS="-i ${OSD_ID}"
else
    ARGS="-i ${OSD_ID} --osd-journal ${JOURNAL_PARTITION} -k ${OSD_DIR}/keyring"
fi
