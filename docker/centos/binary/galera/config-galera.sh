#!/bin/bash

. /opt/kolla/kolla-common.sh

: ${DB_BIND_ADDRESS:=$DB_BIND_ADDRESS}
: ${DB_CLUSTER_NAME:=$DB_CLUSTER_NAME}
: ${DB_CLUSTER_NODES:=$DB_CLUSTER_NODES}
: ${DB_ROOT_PASSWORD:=$DB_ROOT_PASSWORD}
: ${DB_WSREP_METHOD:=$DB_WSREP_METHOD}

CFG=/etc/my.cnf.d/server.cnf
TEMP_FILE=/tmp/mysql-first-time.sql

function configure_files {
    crudini --set $CFG mariadb bind-address ${DB_BIND_ADDRESS}
    crudini --set $CFG mariadb binlog_format ROW
    crudini --set $CFG mariadb character-set-server utf8
    crudini --set $CFG mariadb collation-server utf8_general_ci
    crudini --set $CFG mariadb datadir /var/lib/mysql
    crudini --set $CFG mariadb default-storage-engine innodb
    crudini --set $CFG mariadb init-connect "SET NAMES utf8"
    crudini --set $CFG mariadb innodb_autoinc_lock_mode "2"
    crudini --set $CFG mariadb innodb_flush_log_at_trx_commit "2"
    crudini --set $CFG mariadb innodb_locks_unsafe_for_binlog "1"
    crudini --set $CFG mariadb innodb_log_file_size "100M"
    crudini --set $CFG mariadb query_cache_size "0"
    crudini --set $CFG mariadb query_cache_type "0"
    crudini --set $CFG mariadb wsrep_cluster_address "\"gcomm://${DB_CLUSTER_NODES}\""
    crudini --set $CFG mariadb wsrep_cluster_name "${DB_CLUSTER_NAME}"
    crudini --set $CFG mariadb wsrep_node_name "'`hostname`'"
    crudini --set $CFG mariadb wsrep_provider "/usr/lib64/galera/libgalera_smm.so"
    crudini --set $CFG mariadb wsrep_sst_auth 'root:'${DB_ROOT_PASSWORD}
    crudini --set $CFG mariadb wsrep_sst_method ${DB_WSREP_METHOD}

    if [[ $INNODB_FILE_PER_TABLE == true ]]; then
        crudini --set $CFG mariadb innodb_file_per_table 1
    fi
}

function prepare_query_first_time_file {

    if [ -z "$MARIADB_ROOT_PASSWORD" ]; then
        echo >&2 'error: database is uninitialized and MARIADB_ROOT_PASSWORD not set'
        echo >&2 '  Did you forget to add -e MARIADB_ROOT_PASSWORD=... ?'
        exit 1
    fi

    TEMP_FILE='/tmp/mysql-first-time.sql'
    cat > "$TEMP_FILE" <<-EOSQL
	DELETE FROM mysql.user ;
	CREATE USER 'root'@'%' IDENTIFIED BY '${DB_ROOT_PASSWORD}' ;
	GRANT ALL ON *.* TO 'root'@'%' WITH GRANT OPTION ;
	DROP DATABASE IF EXISTS test ;
	EOSQL

    if [ "$MARIADB_DATABASE" ]; then
        echo "CREATE DATABASE IF NOT EXISTS $MARIADB_DATABASE ;" >> "$TEMP_FILE"
    fi

    if [ "$MARIADB_USER" -a "$MARIADB_PASSWORD" ]; then
        echo "CREATE USER '$MARIADB_USER'@'%' IDENTIFIED BY '$MARIADB_PASSWORD' ;" >> "$TEMP_FILE"

        if [ "$MARIADB_DATABASE" ]; then
            echo "GRANT ALL ON $MARIADB_DATABASE.* TO '$MARIADB_USER'@'%' ;" >> "$TEMP_FILE"
        fi
    fi
    echo "FLUSH PRIVILEGES;" >> "$TEMP_FILE"
}

function populate_db {
    if [[ `ls /var/lib/mysql` == "" ]]; then
        echo "POPULATING NEW DB"
        mysql_install_db
        chmod -R 777 /var/lib/mysql
    else
        echo "DB ALREADY EXISTS"
    fi
}

function configure_db {

    populate_db
    prepare_query_first_time_file
    configure_files
    
}
