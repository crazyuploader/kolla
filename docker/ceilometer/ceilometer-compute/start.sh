#!/bin/sh

. /opt/kolla/kolla-common.sh

: ${CEILOMETER_KEYSTONE_USER:=ceilometer}
: ${ADMIN_TENANT_NAME:=admin}

check_required_vars KEYSTONE_ADMIN_TOKEN KEYSTONE_SERVICE_HOST

cfg=/etc/ceilometer/ceilometer.conf

crudini --set $cfg DEFAULT instance_usage_audit True
crudini --set $cfg DEFAULT instance_usage_audit_period hour
crudini --set $cfg DEFAULT notify_on_state_change vm_and_task_state
crudini --set $cfg DEFAULT notification_driver nova.openstack.common.notifier.rpc_notifier
crudini --set $cfg DEFAULT notification_driver ceilometer.compute.nova_notifier
crudini --set $cfg publisher metering_secret
crudini --set $cfg rabbit_host ${KEYSTONE_SERVICE_HOST}
crudini --set $cfg rabbit_password ${RABBITMQ_PASS}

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
    "${CEILOMETER_KEYSTONE_PASSWORD}"

exec /usr/bin/ceilometer-compute
