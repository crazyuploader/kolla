#!/bin/bash

set -o pipefail

TRUSTEE_DOMAIN_ADMIN_PASSWORD=$1
export OS_PROJECT_DOMAIN_ID=default
export OS_USER_DOMAIN_ID=default
export OS_PROJECT_NAME=admin
export OS_TENANT_NAME=admin
export OS_USERNAME=admin
export OS_PASSWORD=$2
export OS_AUTH_URL=$3
export OS_IDENTITY_API_VERSION=3
ROLE_PATH=$4

function fail_json {
    echo '{"failed": true, "msg": "'$1'", "changed": true}'
    exit 1
}

function exit_json {
    echo '{"failed": false, "changed": '"${changed}"'}'
}

if [[ $(openstack domain list | grep magnum) ]]; then
    exit_json false
fi

changed="true"
TRUSTEE_DOMAIN_ID=$(
    openstack domain create magnum \
        --description "Owns users and projects created by magnum" \
        -f value -c id
)
if [[ $? != 0 ]]; then
    fail_json "${TRUSTEE_DOMAIN_ID}"
fi

TRUSTEE_DOMAIN_ADMIN_ID=$(
    openstack user create trustee_domain_admin \
        --password $TRUSTEE_DOMAIN_ADMIN_PASSWORD \
        --domain=${TRUSTEE_DOMAIN_ID} \
        --or-show \
        -f value -c id
)
if [[ $? != 0 ]]; then
    fail_json "${TRUSTEE_DOMAIN_ADMIN_ID}"
fi

ROLE_ADD=$(openstack --os-identity-api-version 3 role add \
             --user $TRUSTEE_DOMAIN_ADMIN_ID --domain $TRUSTEE_DOMAIN_ID \
             admin
)
if [[ $? != 0 ]]; then
    fail_json "${ROLE_ADD}"
fi

# Compose magnum_trustee.conf file with trustee config
sudo cat >$ROLE_PATH/templates/magnum_trustee.conf << EOL
[trust]
trustee_domain_admin_password=$TRUSTEE_DOMAIN_ADMIN_PASSWORD
trustee_domain_admin_id=$TRUSTEE_DOMAIN_ADMIN_ID
trustee_domain_id=$TRUSTEE_DOMAIN_ID
EOL

unset OS_PROJECT_DOMAIN_ID
unset OS_USER_DOMAIN_ID
unset OS_PROJECT_NAME
unset OS_TENANT_NAME
unset OS_USERNAME
unset OS_PASSWORD
unset OS_AUTH_URL
unset OS_IDENTITY_API_VERSION

set +o pipefail

exit_json
