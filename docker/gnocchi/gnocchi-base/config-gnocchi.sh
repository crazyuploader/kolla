#!/bin/bash

set -e
. /opt/kolla/kolla-common.sh

: ${KEYSTONE_AUTH_PROTOCOL:=http}
: ${ADMIN_TENANT_NAME:=admin}
: ${GNOCCHI_KEYSTONE_USER:=gnocchi}
: ${GNOCCHI_ADMIN_PASSWORD:=kolla}
: ${GNOCCHI_SERVICE_PROTOCOL:=http}
: ${GNOCCHI_SERVICE_PORT:=8041}
: ${GNOCCHI_ARCHIVE_POLICY:=low}
: ${GNOCCHI_STORAGE_BACKEND:=file}
: ${GNOCCHI_API_SERVICE_HOST:=KEYSTONE_ADMIN_SERVICE_HOST}
: ${GNOCCHI_DATA_DIR:-/opt/gnocchi}

check_required_vars KEYSTONE_ADMIN_TOKEN KEYSTONE_ADMIN_SERVICE_HOST \
                    KEYSTONE_ADMIN_SERVICE_PORT KEYSTONE_PUBLIC_SERVICE_HOST \
dump_vars

cat > /openrc <<EOF
export SERVICE_TOKEN="${KEYSTONE_ADMIN_TOKEN}"
export SERVICE_ENDPOINT="${KEYSTONE_AUTH_PROTOCOL}://${KEYSTONE_ADMIN_SERVICE_HOST}:${KEYSTONE_ADMIN_SERVICE_PORT}/v2.0"
EOF


cfg=/etc/gnocchi/gnocchi.conf

crudini --set $cfg \
    storage driver $GNOCCHI_STORAGE_BACKEND
crudini --set $cfg \
    storage file_basepath $GNOCCHI_DATA_DIR
