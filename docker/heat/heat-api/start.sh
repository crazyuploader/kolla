#!/bin/bash
set -e

: ${IP_ADDRESS:=$IP_ADDRESS}
: ${KEYSTONE_AUTH_PROTOCOL:=http}
: ${HEAT_KEYSTONE_USER:=heat}
: ${ADMIN_TENANT_NAME:=admin}

if ! [ "$KEYSTONE_ADMIN_TOKEN" ]; then
	echo "*** Missing KEYSTONE_ADMIN_TOKEN" >&2
	exit 1
fi

if ! [ "$HEAT_KEYSTONE_PASSWORD" ]; then
	HEAT_KEYSTONE_PASSWORD=$(openssl rand -hex 15)
	export HEAT_KEYSTONE_PASSWORD
fi

if [ -z "$IP_ADDRESS" ]; then
	echo >&2 'error: IP_ADDRESS is not set.'
	echo >&2 '   Be sure to set IP_ADDRESS so it can be placed in heat configurations'
	exit 1
fi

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
keystone role-create --name heat_stack_user

exec /usr/bin/heat-api
