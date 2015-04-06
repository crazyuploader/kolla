#!/bin/bash

set -e

. /opt/kolla/kolla-common.sh
. /opt/kolla/config-cinder.sh

: ${CINDER_DB_USER:=cinder}
: ${CINDER_DB_NAME:=cinder}
: ${KEYSTONE_AUTH_PROTOCOL:=http}
: ${CINDER_KEYSTONE_USER:=cinder}
: ${ADMIN_TENANT_NAME:=admin}

if ! [ "$CINDER_DB_PASSWORD" ]; then
        CINDER_DB_PASSWORD=$(openssl rand -hex 15)
        export CINDER_DB_PASSWORD
fi

check_required_vars KEYSTONE_ADMIN_TOKEN KEYSTONE_ADMIN_SERVICE_HOST \
                    CINDER_ADMIN_PASSWORD PUBLIC_IP CINDER_API_SERVICE_HOST

#-----Cinder.conf setup-----

# Cinder database
crudini --set /etc/cinder/cinder.conf \
	DEFAULT \
	db_driver \
	"cinder.db"

# Rabbit
crudini --set /etc/cinder/cinder.conf \
	DEFAULT \
	rabbit_host \
	"127.0.0.1"
crudini --set /etc/cinder/cinder.conf \
	DEFAULT \
	rabbit_port \
	"5672"
crudini --set /etc/cinder/cinder.conf \
	DEFAULT \
	rabbit_hosts \
	"127.0.0.1:5672"
crudini --set /etc/cinder/cinder.conf \
	DEFAULT \
	rabbit_userid \
	"guest"
crudini --set /etc/cinder/cinder.conf \
	DEFAULT \
        rabbit_password \
	"guest"
crudini --set /etc/cinder/cinder.conf \
	DEFAULT \
	rabbit_virtual_host \
	"/"
crudini --set /etc/cinder/cinder.conf \
	DEFAULT \
	rabbit_ha_queues \
	"False"

# control_exchange
crudini --set /etc/cinder/cinder.conf \
	DEFAULT \
	control_exchange \
	"openstack"

# osapi
crudini --set /etc/cinder/cinder.conf \
	DEFAULT \
        osapi_volume_listen \
	"0.0.0.0"

# iscsi
crudini --set /etc/cinder/cinder.conf \
	DEFAULT \
	iscsi_ip_address \
	"127.0.0.1"
crudini --set /etc/cinder/cinder.conf \
	DEFAULT \
    	iscsi_helper \
	"tgtadm"

# volume_group
crudini --set /etc/cinder/cinder.conf \
	DEFAULT \
	volume_group \
    	"cinder-volumes"

wait_for 30 1 check_for_os_service_running keystone

export SERVICE_TOKEN="${KEYSTONE_ADMIN_TOKEN}"
export SERVICE_ENDPOINT="${KEYSTONE_AUTH_PROTOCOL}://${KEYSTONE_ADMIN_SERVICE_HOST}:35357/v2.0"

crux user-create --update \
    -n "${CINDER_KEYSTONE_USER}" \
    -p "${CINDER_KEYSTONE_PASSWORD}" \
    -t "${ADMIN_TENANT_NAME}" \
    -r admin

crux endpoint-create --remove-all \
    -n cinder -t volume \
    -P "http://${PUBLIC_IP}:8776/v1/\$(tenant_id)s" \
    -A "http://${CINDER_API_SERVICE_HOST}:8776/v1/\$(tenant_id)s" \
    -I "http://${CINDER_API_SERVICE_HOST}:8776/v1/\$(tenant_id)s"

/bin/keystone user-create --name ${CINDER_KEYSTONE_USER} --pass ${CINDER_ADMIN_PASSWORD}
/bin/keystone role-create --name ${CINDER_KEYSTONE_USER}
/bin/keystone user-role-add --user ${CINDER_KEYSTONE_USER} --role admin --tenant ${ADMIN_TENANT_NAME}

echo "Starting cinder-api"
exec /usr/bin/cinder-api
