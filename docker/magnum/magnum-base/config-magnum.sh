#!/bin/bash

set -e

. /opt/kolla/kolla-common.sh

: ${ADMIN_TENANT_NAME:=admin}
: ${MAGNUM_DB_NAME:=magnum}
: ${MAGNUM_DB_USER:=magnum}
: ${MAGNUM_KEYSTONE_USER:=magnum}
: ${KEYSTONE_AUTH_PROTOCOL:=http}
: ${PUBLIC_IP:=$MAGNUM_API_PORT_9511_TCP_ADDR}
: ${RABBIT_USER:=guest}
: ${RABBIT_PASSWORD:=guest}

check_required_vars MAGNUM_DB_PASSWORD MAGNUM_KEYSTONE_PASSWORD \
                    KEYSTONE_PUBLIC_SERVICE_HOST RABBITMQ_SERVICE_HOST

fail_unless_db
dump_vars

cat > /openrc <<EOF
export OS_AUTH_URL="http://${KEYSTONE_PUBLIC_SERVICE_HOST}:5000/v2.0"
export OS_USERNAME="${MAGNUM_KEYSTONE_USER}"
export OS_PASSWORD="${MAGNUM_KEYSTONE_PASSWORD}"
export OS_TENANT_NAME="${ADMIN_TENANT_NAME}"
EOF

crudini --set /etc/magnum/magnum.conf DEFAULT log_file \
    ""
crudini --set /etc/magnum/magnum.conf DEFAULT use_stderr \
    true
crudini --set /etc/magnum/magnum.conf DEFAULT rpc_backend \
    magnum.openstack.common.rpc.impl_kombu
crudini --set /etc/magnum/magnum.conf DEFAULT rabbit_host \
    ${RABBITMQ_SERVICE_HOST}
crudini --set /etc/magnum/magnum.conf DEFAULT rabbit_userid \
    ${RABBIT_USER}
crudini --set /etc/magnum/magnum.conf DEFAULT rabbit_password \
    ${RABBIT_PASSWORD}
crudini --set /etc/magnum/magnum.conf database connection \
    mysql://${MAGNUM_DB_USER}:${MAGNUM_DB_PASSWORD}@${MARIADB_SERVICE_HOST}/${MAGNUM_DB_NAME}
crudini --set /etc/magnum/magnum.conf DEFAULT admin_user \
    admin
crudini --set /etc/magnum/magnum.conf keystone_authtoken auth_protocol \
    "${KEYSTONE_AUTH_PROTOCOL}"
crudini --set /etc/magnum/magnum.conf keystone_authtoken auth_host \
    "${KEYSTONE_PUBLIC_SERVICE_HOST}"
crudini --set /etc/magnum/magnum.conf keystone_authtoken auth_port \
    5000
crudini --set /etc/magnum/magnum.conf keystone_authtoken auth_uri \
    "${KEYSTONE_AUTH_PROTOCOL}://${KEYSTONE_PUBLIC_SERVICE_HOST}:5000/v2.0"
crudini --set /etc/magnum/magnum.conf  keystone_authtoken admin_tenant_name \
    "${ADMIN_TENANT_NAME}"
crudini --set /etc/magnum/magnum.conf keystone_authtoken admin_user \
    "${MAGNUM_KEYSTONE_USER}"
crudini --set /etc/magnum/magnum.conf keystone_authtoken admin_password \
    "${MAGNUM_KEYSTONE_PASSWORD}"
crudini --set /etc/magnum/magnum.conf keystone_authtoken auth_uri \
    "${KEYSTONE_AUTH_PROTOCOL}://${KEYSTONE_PUBLIC_SERVICE_HOST}:5000/v2.0"
crudini --set /etc/magnum/magnum.conf api host $PUBLIC_IP
