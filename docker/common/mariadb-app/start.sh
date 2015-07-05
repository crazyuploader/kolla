#!/bin/bash
set -e

. /opt/kolla/kolla-common.sh

: ${DEFAULT_STORAGE_ENGINE:=innodb}
: ${COLLATION_SERVER:=utf8_general_ci}
: ${INIT_CONNECT:=SET NAMES utf8}
: ${CHAR_SET_SERVER:=utf8}
: ${INNODB_FILE_PER_TABLE:=true}
: ${DB_DATADIR:=/var/lib/mysql}

TEMP_FILE="/tmp/mysql-first-time.sql"

CMD=mysqld_safe
PATH=/usr/libexec:$PATH
export PATH

check_required_vars MARIADB_ROOT_PASSWORD MARIADB_MAX_CONNECTIONS MARIADB_SERVICE_HOST

server_cnf=/etc/my.cnf.d/server.cnf

crudini --set $server_cnf mysqld bind-address "${MARIADB_SERVICE_HOST}"
crudini --set $server_cnf mysqld default-storage-engine "$DEFAULT_STORAGE_ENGINE"
crudini --set $server_cnf mysqld collation-server "$COLLATION_SERVER"
crudini --set $server_cnf mysqld init-connect "'${INIT_CONNECT}'"
crudini --set $server_cnf mysqld character-set-server "$CHAR_SET_SERVER"
crudini --set $server_cnf mysqld max_connections "$MARIADB_MAX_CONNECTIONS"
if [[ "${INNODB_FILE_PER_TABLE}" =~ [Tt][Rr][Uu][Ee] ]]; then
    crudini --set $server_cnf mysqld innodb_file_per_table 1
fi

if [ -z "$(ls -A ${DB_DATADIR})" ]; then
    mysql_install_db --user=mysql --datadir="$DB_DATADIR"

    # These statements _must_ be on individual lines, and _must_ end with
    # semicolons (no line breaks or comments are permitted).
    # TODO proper SQL escaping on ALL the things D:
    TEMP_FILE='/tmp/mysql-first-time.sql'
    cat > "$TEMP_FILE" <<-EOSQL
DELETE FROM mysql.user;
CREATE USER 'root'@'%' IDENTIFIED BY '${MARIADB_ROOT_PASSWORD}';
GRANT ALL ON *.* TO 'root'@'%' WITH GRANT OPTION;
DROP DATABASE IF EXISTS test;
FLUSH PRIVILEGES;
EOSQL

    set -- "$@" --init-file="$TEMP_FILE"
fi

chown -R mysql:mysql "${DB_DATADIR}"

exec "$CMD" "$@"
