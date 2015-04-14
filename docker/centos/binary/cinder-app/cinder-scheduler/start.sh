#!/bin/bash

set -e

. /opt/kolla/kolla-common.sh
. /opt/kolla/config-cinder.sh

## Check DB connectivity and required variables
fail_unless_db

check_required_vars MARIADB_SERVICE_HOST DB_ROOT_PASSWORD \
                    CINDER_DB_NAME CINDER_DB_USER CINDER_DB_PASSWORD \
                    CINDER_SCHEDULER_LOG_FILE
cfg=/etc/cinder/cinder.conf

# Setup the cinder database
mysql -h ${MARIADB_SERVICE_HOST} -u root -p${DB_ROOT_PASSWORD} mysql <<EOF
CREATE DATABASE IF NOT EXISTS ${CINDER_DB_NAME};
GRANT ALL PRIVILEGES ON ${CINDER_DB_NAME}.* TO
        '${CINDER_DB_USER}'@'%' IDENTIFIED BY '${CINDER_DB_PASSWORD}'
EOF

# Initialize the Cinder DB
/bin/sh -c "cinder-manage db sync" cinder

# Logging
crudini --set $cfg \
    DEFAULT \
    log_file \
    "${CINDER_SCHEDULER_LOG_FILE}"

# Start cinder-scheduler
echo "Starting cinder-scheduler"
exec /usr/bin/cinder-scheduler --config-file $cfg
