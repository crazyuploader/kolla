#!/bin/sh

: ${CEILOMETER_DB_USER:=ceilometer}
: ${CEILOMETER_DB_NAME:=ceilometer}
: ${KEYSTONE_AUTH_PROTOCOL:=http}
: ${CEILOMETER_KEYSTONE_USER:=admin}
: ${CEILOMETER_ADMIN_PASSWORD:=kolla}
: ${ADMIN_TENANT_NAME:=admin}
: ${METERING_SECRET:=ceilometer}

if ! [ "$KEYSTONE_ADMIN_TOKEN" ]; then
	echo "*** Missing KEYSTONE_ADMIN_TOKEN" >&2
	exit 1
fi

if ! [ "$DB_ROOT_PASSWORD" ]; then
	echo "*** Missing DB_ROOT_PASSWORD" >&2
	exit 1
fi

if ! [ "$CEILOMETER_DB_PASSWORD" ]; then
	CEILOMETER_DB_PASSWORD=$(openssl rand -hex 15)
	export CEILOMETER_DB_PASSWORD
fi

export SERVICE_TOKEN="${KEYSTONE_ADMIN_TOKEN}"
export SERVICE_ENDPOINT="${KEYSTONE_AUTH_PROTOCOL}://${KEYSTONEMASTER_35357_PORT_35357_TCP_ADDR}:35357/v2.0"

/usr/bin/keystone user-create --name ${CEILOMETER_KEYSTONE_USER} --pass ${CEILOMETER_ADMIN_PASSWORD}
/usr/bin/keystone role-create --name ${CEILOMETER_KEYSTONE_USER}
/usr/bin/keystone user-role-add --user ${CEILOMETER_KEYSTONE_USER} --role admin --tenant ${ADMIN_TENANT_NAME}


#MongoDB Setup
mongo_cfg=/etc/mongodb.conf
crudini --set $mongo_cfg \
    bind_ip
    ${KEYSTONE_SERVICE_HOST}
crudini --set $mongo_cfg \
    small_files
    true
exec /usr/bin/mongod

/bin/mongo --host ${KEYSTONE_SERVICE_HOST} --eval '
  db = db.getSiblingDB("ceilometer");
  db.addUser({user: "ceilometer",
  pwd: $CEILOMETER_DB_PASSWORD,
  roles: [ "readWrite", "dbAdmin" ]})'


cfg=/etc/ceilometer/ceilometer.conf

crudini --set $cfg \
    DEFAULT connection
    mongodb://ceilometer:${CEILOMETER_DB_PASSWORD}@${KEYSTONE_SERVICE_HOST}:27017/ceilometer
crudini --set $cfg
    DEFAULT rpc_backend rabbit
crudini --set $cfg
    DEFAULT rabbit_host ${KEYSTONE_SERVICE_HOST}
crudini --set $cfg
    DEFAULT rabbit_password ${RABBITMQ_PASS}

crudini --set $cfg \
    keystone_authtoken \
    auth_uri \
    "http://${KEYSTONE_SERVICE_HOST}:5000/"
crudini --set $cfg \
    keystone_authtoken \
    admin_tenant_name \
    "${ADMIN_TENANT_NAME}"
crudini --set $cfg \
    keystone_authtoken \
    admin_user \
    "${CEILOMETER_KEYSTONE_USER}"
crudini --set $cfg \
    keystone_authtoken \
    admin_password \
    ${CEILOMETER_ADMIN_PASSWORD}

crudini --set $cfg \
    service_credentials \
    os_auth_url \
    ${KEYSTONE_AUTH_PROTOCOL}://${KEYSTONE_SERVICE_HOST}:5000/
crudini --set $cfg \
    service_credentials \
    os_username \
    ceilometer
crudini --set $cfg \
    service_credentials \
    os_tenant_name \
    service
crudini --set $cfg \
    service_credentials \
    os_password \
    ${CEILOMETER_ADMIN_PASSWORD}

crudini --set $cfg \
    publisher
    metering_secret
    ${METERING_SECRET}

exec /usr/bin/openstack-ceilometer-api
exec /usr/bin/openstack-ceilometer-notification
exec /usr/bin/openstack-ceilometer-central
exec /usr/bin/openstack-ceilometer-collector
exec /usr/bin/openstack-ceilometer-alarm-eveluator
exec /usr/bin/openstack-ceilometer-alarm-notifier
