#!/bin/bash

set -e

CMD="/usr/bin/murano-api"
ARGS="--config-file /etc/murano/murano.conf"

. /opt/kolla/kolla-common.sh
. /opt/kolla/config-murano.sh

check_required_vars DB_ROOT_PASSWORD \
                    MURANO_DB_NAME \
                    MURANO_DB_PASSWORD \
                    MURANO_DB_USER \
                    MARIADB_SERVICE_HOST

if [ "${INIT_MURANO_DB}" == "true" ]; then
    mysql -h ${MARIADB_SERVICE_HOST} -u root -p${DB_ROOT_PASSWORD} mysql <<EOF
CREATE DATABASE IF NOT EXISTS ${MURANO_DB_NAME} DEFAULT CHARACTER SET utf8;
GRANT ALL PRIVILEGES ON ${MURANO_DB_NAME}.* TO
       '${MURANO_DB_USER}'@'%' IDENTIFIED BY '${MURANO_DB_PASSWORD}'

EOF
    murano-db-manage --config-file /etc/murano/murano.conf upgrade
fi

exec $CMD $ARGS
