#!/usr/bin/env bash

set -eu
set -o pipefail

BACKUP_DIR=/backup/
DEFAULT_MY_CNF="/etc/mysql/my.cnf"
REPLICA_MY_CNF="$(mktemp)"

# Cleanup function to remove the REPLICA_MY_CNF file
cleanup() {
    rm -f $REPLICA_MY_CNF
}

# Set trap to ensure cleanup occurs on exit or error
trap cleanup EXIT

cd $BACKUP_DIR

# Execute a full backup
backup_full() {
    echo "Taking a full backup"
    LAST_FULL_DATE=$(date +%d-%m-%Y)
    mariabackup \
        --defaults-file=$REPLICA_MY_CNF \
        --backup \
        --stream=xbstream \
        --history=$LAST_FULL_DATE | gzip > \
        $BACKUP_DIR/mysqlbackup-$(date +%d-%m-%Y-%s).qp.xbc.xbs.gz
    echo $LAST_FULL_DATE > $BACKUP_DIR/last_full_date
}

# Execute an incremental backup
backup_incremental() {
    echo "Taking an incremental backup"
    if [ -r $BACKUP_DIR/last_full_date ]; then
        LAST_FULL_DATE=$(cat $BACKUP_DIR/last_full_date)
    fi
    if [ -z $LAST_FULL_DATE ]; then
        LAST_FULL_DATE=$(date +%d-%m-%Y)
    fi
    mariabackup \
        --defaults-file=$REPLICA_MY_CNF \
        --backup \
        --stream=xbstream \
        --incremental-history-name=$LAST_FULL_DATE \
        --history=$LAST_FULL_DATE | gzip > \
        $BACKUP_DIR/incremental-$(date +%H)-mysqlbackup-$(date +%d-%m-%Y-%s).qp.xbc.xbs.gz
}

get_and_set_replica_server() {
    HOST="$(grep '^host' $DEFAULT_MY_CNF | awk -F '=' '{print $2}' | xargs)"
    USER="$(grep '^user' $DEFAULT_MY_CNF | awk -F '=' '{print $2}' | xargs)"
    PASS="$(grep '^password' $DEFAULT_MY_CNF | awk -F '=' '{print $2}' | xargs)"

    ALL_HOSTS_SELECT="SELECT REGEXP_REPLACE(VARIABLE_VALUE, ':[0-9]*','') FROM information_schema.GLOBAL_STATUS WHERE VARIABLE_NAME = 'wsrep_incoming_addresses';"
    ALL_HOSTS=$(mysql -h $HOST -u ${USER} -p${PASS} -s -N -e "$ALL_HOSTS_SELECT")

    ACTIVE_HOST_SELECT='SELECT @@hostname;'
    ACTIVE_HOST=$(mysql -h $HOST -u ${USER} -p${PASS} -s -N -e "$ACTIVE_HOST_SELECT" | xargs getent hosts | awk '{print $1}')

    REPLICA_HOST=$(echo $ALL_HOSTS | sed -e "s/$ACTIVE_HOST//g" | awk -F ',' '{print $1}')

    cp $DEFAULT_MY_CNF $REPLICA_MY_CNF
    sed -i "s/$HOST/$REPLICA_HOST/g" $REPLICA_MY_CNF
}

if [ -n "$BACKUP_TYPE" ]; then
    get_and_set_replica_server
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
