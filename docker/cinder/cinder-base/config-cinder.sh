#!/bin/sh

set -e

. /opt/kolla/kolla-common.sh

: ${ADMIN_TENANT_NAME:=admin}
: ${CINDER_DB_NAME:=cinder}
: ${CINDER_DB_USER:=cinder}
: ${CINDER_KEYSTONE_USER:=cinder}
: ${KEYSTONE_AUTH_PROTOCOL:=http}
: ${PUBLIC_IP:=$CINDER_API_PORT_8004_TCP_ADDR}
: ${RABBIT_USER:=guest}
: ${RABBIT_PASSWORD:=guest}

check_required_vars CINDER_DB_PASSWORD CINDER_KEYSTONE_PASSWORD \
                    KEYSTONE_PUBLIC_SERVICE_HOST RABBITMQ_SERVICE_HOST \
                    GLANCE_API_SERVICE_HOST MARIADB_SERVICE_HOST
fail_unless_db
dump_vars

cat > /openrc <<EOF
export OS_AUTH_URL="http://${KEYSTONE_PUBLIC_SERVICE_HOST}:5000/v2.0"
export OS_USERNAME="${CINDER_KEYSTONE_USER}"
export OS_PASSWORD="${CINDER_KEYSTONE_PASSWORD}"
export OS_TENANT_NAME="${ADMIN_TENANT_NAME}"
EOF

# logs
crudini --set /etc/cinder/cinder.conf \
	DEFAULT \
	log_dir \
	"/var/log/cinder/"
crudini --set /etc/cinder/cinder.conf \
	DEFAULT \
	log_file \
	"/var/log/cinder/cinder.log"

# verbose
crudini --set /etc/cinder/cinder.conf \
	DEFAULT \
        verbose \
	"True"

# debug
crudini --set /etc/cinder/cinder.conf \
	DEFAULT \
	debug \
	"False"

# backend
crudini --set /etc/cinder/cinder.conf \
        DEFAULT \
        rpc_backend \
        "cinder.openstack.common.rpc.impl_kombu"

# rabbit
crudini --set /etc/cinder/cinder.conf \
        DEFAULT \
        rabbit_host \
        "${RABBITMQ_SERVICE_HOST}"
crudini --set /etc/cinder/cinder.conf \
        DEFAULT \
        rabbit_userid \
        "${RABBIT_USER}"
crudini --set /etc/cinder/cinder.conf \
        DEFAULT \
        rabbit_password \
        "${RABBIT_PASSWORD}"

# glance
crudini --set /etc/cinder/cinder.conf \
        DEFAULT \
        glance_host \
        "${GLANCE_API_SERVICE_HOST}"

# database
crudini --set /etc/cinder/cinder.conf \
        database \
        connection \
        "mysql://${CINDER_DB_USER}:${CINDER_DB_PASSWORD}@${MARIADB_SERVICE_HOST}/${CINDER_DB_NAME}"

# keystone
crudini --set /etc/cinder/cinder.conf \
        DEFAULT \
        auth_strategy \
        "keystone"
crudini --set /etc/cinder/cinder.conf \
        keystone_authtoken \
        auth_protocol \
        "${KEYSTONE_AUTH_PROTOCOL}"
crudini --set /etc/cinder/cinder.conf \
        keystone_authtoken \
        auth_host \
        "${KEYSTONE_PUBLIC_SERVICE_HOST}"
crudini --set /etc/cinder/cinder.conf \
        keystone_authtoken \
        auth_port \
        "5000"
crudini --set /etc/cinder/cinder.conf \
        keystone_authtoken \
        auth_uri \
        "${KEYSTONE_AUTH_PROTOCOL}://${KEYSTONE_PUBLIC_SERVICE_HOST}:5000/v2.0"
crudini --set /etc/cinder/cinder.conf \
        keystone_authtoken \
        admin_tenant_name \
        "${ADMIN_TENANT_NAME}"
crudini --set /etc/cinder/cinder.conf \
        keystone_authtoken \
        admin_user \
        "${CINDER_KEYSTONE_USER}"
crudini --set /etc/cinder/cinder.conf \
        keystone_authtoken \
        admin_password \
        "${CINDER_KEYSTONE_PASSWORD}"
