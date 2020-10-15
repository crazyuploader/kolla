#!/usr/bin/env bash

set -eu
set -o pipefail

# Execute a full backup
backup_full() {
    echo "Taking a full backup"
    HISTORY_NAME=$(date +%d-%m-%Y)
    mariabackup \
        --defaults-file=/etc/mysql/my.cnf \
        --backup \
        --stream=xbstream \
        --history=$HISTORY_NAME | gzip > \
        $BACKUP_DIR/mysqlbackup-$(date +%d-%m-%Y-%s).qp.xbc.xbs.gz
    echo $HISTORY_NAME > $BACKUP_DIR/history_name
}

# Execute an incremental backup
backup_incremental() {
    echo "Taking an incremental backup"
    if [ -r $BACKUP_DIR/history_name ]
    then
      HISTORY_NAME=$(cat $BACKUP_DIR/history_name)
    fi
    if [ -z $HISTORY_NAME]
    then
      HISTORY_NAME=$(date +%d-%m-%Y)
    fi
    mariabackup \
        --defaults-file=/etc/mysql/my.cnf \
        --backup \
        --stream=xbstream \
        --incremental-history-name=$HISTORY_NAME \
        --history=$HISTORY_NAME | gzip > \
        $BACKUP_DIR/incremental-$(date +%H)-mysqlbackup-$(date +%d-%m-%Y-%s).qp.xbc.xbs.gz
}

BACKUP_DIR=/backup/
cd $BACKUP_DIR

if [ -n $BACKUP_TYPE ]; then
    case $BACKUP_TYPE in
        "full")
        backup_full
        ;;
        "incremental")
        backup_incremental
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
