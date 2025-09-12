#!/usr/bin/env bash

set -eu
set -o pipefail

BACKUP_DIR=/backup/
FULL_FILE="$BACKUP_DIR/last_full.mbs"
INC_FILE="$BACKUP_DIR/last_inc.mbs"

cleanup_previous() {
    rm -rf $BACKUP_DIR/restore
    rm -f $FULL_FILE
    rm -f $INC_FILE
}

change_prefix() {
    echo "Changing xtrabackup_* prefix to mariadb_backup_*"
    find . -maxdepth 1  -name "xtrabackup_*" -exec bash -c 'echo mv $0 ${0/xtrabackup_/mariadb_backup_}' {} \;
    find . -maxdepth 1  -name "xtrabackup_*" -exec bash -c 'mv $0 ${0/xtrabackup_/mariadb_backup_}' {} \;
}

prepare_restore_full() {
    cleanup_previous
    mkdir -p $BACKUP_DIR/restore/full
    gunzip -k -c $(cat "${BACKUP_DIR}/last_full_file") > $FULL_FILE
    mbstream -x -C $BACKUP_DIR/restore/full < $FULL_FILE
    pushd $BACKUP_DIR/restore/full
    change_prefix
    popd
    mariabackup --prepare --target-dir $BACKUP_DIR/restore/full
}

if [ -n "${BACKUP_TYPE}" ]; then
    case "${BACKUP_TYPE}" in
        "full")
            prepare_restore_full
            ;;
        "incremental")
            #TODO: find a way to use incremental backup nicely
            exit 1
            ;;
        *)
            echo "Only full or incremental options are supported."
            exit 1
            ;;
    esac
else
    echo "You need to specify either full or incremental backup options."
    exit 1
fi
