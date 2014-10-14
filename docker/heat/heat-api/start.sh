#!/bin/bash
set -e

. /opt/kolla/kolla-common.sh
. /opt/kolla/config-heat.sh

check_required_vars KEYSTONE_ADMIN_TOKEN KEYSTONE_ADMIN_SERVICE_HOST \
                    HEAT_KEYSTONE_USER HEAT_KEYSTONE_PASSWORD \
                    KEYSTONE_AUTH_PROTOCOL ADMIN_TENANT_NAME \
                    PUBLIC_IP

check_for_keystone

export SERVICE_TOKEN="${KEYSTONE_ADMIN_TOKEN}"
export SERVICE_ENDPOINT="${KEYSTONE_AUTH_PROTOCOL}://${KEYSTONE_ADMIN_SERVICE_HOST}:35357/v2.0"
crux user-create -n ${HEAT_KEYSTONE_USER} \
    -p ${HEAT_KEYSTONE_PASSWORD} \
    -t ${ADMIN_TENANT_NAME} \
    -r admin

crux endpoint-create -n ${HEAT_KEYSTONE_USER} -t orchestration \
    -I "http://${HEAT_REST_API_SERVICE_HOST}:8004/v1/%\(tenant_id\)s" \
    -P "http://${PUBLIC_IP}:8004/v1/%\(tenant_id\)s" \
    -A "http://${HEAT_REST_API_SERVICE_HOST}:8004/v1/%\(tenant_id\)s"

#crux endpoint-create -n ${HEAT_KEYSTONE_USER} -t cloudformation \
#    -I "http://${HEAT_CFN_API_SERVICE_HOST}:8000/v1" \
#    -P "http://${PUBLIC_IP}:8000/v1" \
#    -A "http://${HEAT_CFN_API_SERVICE_HOST}:8000/v1"

# will use crux after https://github.com/larsks/crux/issues/1 is implemented
openstack user role list --os-token="${KEYSTONE_ADMIN_TOKEN}" --os-url $SERVICE_ENDPOINT --os-project-name keystone -f csv | tail -n +2 | awk -F, '{print $2}' | grep heat_stack_user
if [ $? -ne 0 ]; then
    keystone role-create --name heat_stack_user
fi

exec /usr/bin/heat-api
