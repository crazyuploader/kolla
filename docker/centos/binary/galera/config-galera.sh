#!/bin/bash

. /opt/kolla/kolla-common.sh

: ${BIND_ADDRESS:=0.0.0.0}
: ${BINLOG_FORMAT:=ROW}
: ${CHAR_SET_SERVER:=utf8}
: ${CLUSTER_NAME:='cluster1'}
: ${CLUSTER_NODES:=$CLUSTER_NODES}
: ${COLLATION_SERVER:='utf8_general_ci'}
: ${DATADIR:=/var/lib/mysql}
: ${DB_ROOT_PASSWORD:=$DB_ROOT_PASSWORD}
: ${DEFAULT_STORAGE_ENGINE:=innodb}
: ${INIT_CONNECT:=SET NAMES utf8}
: ${INNODB_AUTOINC_LOCK_MODE:="2"}
: ${INNODB_FILE_PER_TABLE:=true}
: ${INNODB_FLUSH_LOG_AT_TRX_COMMIT:="2"}
: ${INNODB_LOCKS_UNSAFE_FOR_BINLOG:="1"}
: ${INNODB_LOG_SIZE:="100M"}
: ${QUERY_CACHE_SIZE:="0"}
: ${QUERY_CACHE_TYPE:="0"}
: ${NODE_IP_ADDRESS:=''}
: ${NODE_NAME:=`hostname`}
: ${TEMP_FILE:='/tmp/mysql-first-time.sql'}
: ${WSREP_AUTH:='root:'$DB_ROOT_PASSWORD}
: ${WSREP_METHOD:=mysqldump}

server_cnf=/etc/my.cnf.d/server.cnf
PATH=/usr/libexec:$PATH
export PATH

check_required_vars DB_ROOT_PASSWORD
dump_vars

function configure_files {
	crudini --set $server_cnf mariadb bind-address ${BIND_ADDRESS}
	crudini --set $server_cnf mariadb binlog_format ${BINLOG_FORMAT}
	crudini --set $server_cnf mariadb character-set-server ${CHAR_SET_SERVER}
	crudini --set $server_cnf mariadb collation-server ${COLLATION_SERVER}
	crudini --set $server_cnf mariadb datadir ${DATADIR}
	crudini --set $server_cnf mariadb default-storage-engine ${DEFAULT_STORAGE_ENGINE}
	crudini --set $server_cnf mariadb init-connect ${INIT_CONNECT}
	crudini --set $server_cnf mariadb innodb_autoinc_lock_mode ${INNODB_AUTOINC_LOCK_MODE}
	crudini --set $server_cnf mariadb innodb_flush_log_at_trx_commit ${INNODB_FLUSH_LOG_AT_TRX_COMMIT}
	crudini --set $server_cnf mariadb innodb_locks_unsafe_for_binlog ${INNODB_LOCKS_UNSAFE_FOR_BINLOG}
	crudini --set $server_cnf mariadb innodb_log_file_size ${INNODB_LOG_SIZE}
	crudini --set $server_cnf mariadb query_cache_size ${QUERY_CACHE_SIZE}
	crudini --set $server_cnf mariadb query_cache_type ${QUERY_CACHE_TYPE}
	crudini --set $server_cnf mariadb wsrep_cluster_address "\"gcomm://${CLUSTER_NODES}\""
	crudini --set $server_cnf mariadb wsrep_cluster_name "'${CLUSTER_NAME}'"
	crudini --set $server_cnf mariadb wsrep_node_name "'${NODE_NAME}'"
	crudini --set $server_cnf mariadb wsrep_provider "/usr/lib64/galera/libgalera_smm.so"
	crudini --set $server_cnf mariadb wsrep_sst_auth ${WSREP_AUTH}
	crudini --set $server_cnf mariadb wsrep_sst_method ${WSREP_METHOD}
	
	if [[ $INNODB_FILE_PER_TABLE == true ]]; then
		crudini --set $server_cnf mariadb innodb_file_per_table 1
	fi
	
	if [[ $NODE_IP_ADDRESS != '' ]]; then
		crudini --set $server_cnf mariadb wsrep_node_address "'${NODE_IP_ADDRESS}'"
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

function configure_db {     
	prepare_query_first_time_file
	configure_files
}