#!/bin/sh

. /opt/kolla/kolla-common.sh
. /opt/kolla/config-heat.sh

check_required_vars MARIADB_SERVICE_HOST DB_ROOT_PASSWORD \
                    HEAT_DB_NAME HEAT_DB_USER HEAT_DB_PASSWORD
check_for_db

mysql -h ${MARIADB_SERVICE_HOST} -u root -p${DB_ROOT_PASSWORD} mysql <<EOF
CREATE DATABASE IF NOT EXISTS ${HEAT_DB_NAME};
GRANT ALL PRIVILEGES ON heat* TO
    '${HEAT_DB_USER}'@'%' IDENTIFIED BY '${HEAT_DB_PASSWORD}'

EOF

/usr/bin/heat-manage db_sync

exec /usr/bin/heat-engine
